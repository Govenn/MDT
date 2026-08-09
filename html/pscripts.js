// POLICE MDT | pscripts.js — Pscripts-style pages
(function () {
    'use strict';

    function nui(event, data) {
        return fetch(`https://${GetParentResourceName()}/${event}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data || {})
        }).then(r => r.json()).catch(() => ({}));
    }

    function esc(s) {
        if (!s) return '';
        const d = document.createElement('div');
        d.textContent = s;
        return d.innerHTML;
    }

    function fmtDate(d) {
        if (!d) return '—';
        try { return new Date(d).toLocaleString(); } catch { return d; }
    }

  // ── Dashboard widgets ─────────────────────────────────────
    let judgmentCitizens = [];
    let judgmentCharges = [];

    function loadDashboardWidgets() {
        nui('getDashboardWidgets').then(data => {
            renderChat(data.chat || []);
            renderFeed('widgetIncidentsList', data.incidents || [], 'incident');
            renderFeed('widgetBolosList', data.bolos || [], 'bolo');
            renderBulletins(data.bulletins || []);
        });
        loadActiveUnitsWidget();
    }

    function renderChat(messages) {
        const el = document.getElementById('widgetChatMessages');
        if (!el) return;
        if (!messages.length) {
            el.innerHTML = '<div class="feed-item"><div class="sub">No messages yet.</div></div>';
            return;
        }
        el.innerHTML = messages.reverse().map(m => `
            <div class="chat-msg">
                <div class="avatar">${esc((m.author_name || '?')[0])}</div>
                <div>
                    <div class="meta">${esc(m.author_name)} · ${fmtDate(m.created_at)}</div>
                    <div class="text">${esc(m.message)}</div>
                </div>
            </div>`).join('');
    }

    function renderFeed(containerId, items, type) {
        const el = document.getElementById(containerId);
        if (!el) return;
        if (!items.length) {
            el.innerHTML = '<div class="sub" style="color:var(--text-muted);padding:8px 0;">Nothing recent.</div>';
            return;
        }
        el.innerHTML = items.map(item => {
            const title = item.title || item.subject_name || `INC #${item.id}`;
            const sub = (item.description || '').slice(0, 80);
            const badge = item.status === 'OPEN' || item.status === 'ACTIVE'
                ? `<span class="badge badge-open">${esc(item.status)}</span>` : '';
            return `<div class="feed-item">
                <div class="title">${esc(title)} ${badge}</div>
                <div class="sub">${esc(sub)}</div>
                <div class="sub" style="margin-top:4px;">${fmtDate(item.created_at)}</div>
            </div>`;
        }).join('');
    }

    function renderBulletins(items) {
        const el = document.getElementById('widgetBulletinList');
        if (!el) return;
        if (!items.length) {
            el.innerHTML = '<div style="text-align:center;padding:24px;color:var(--text-muted);">No bulletins available.</div>';
            return;
        }
        el.innerHTML = items.map(b => `
            <div class="feed-item">
                <div class="title">${esc(b.title)}</div>
                <div class="sub">${esc(b.content)}</div>
                <div class="sub">${esc(b.author_name)} · ${fmtDate(b.created_at)}</div>
            </div>`).join('');
    }

    function loadActiveUnitsWidget() {
        nui('getEmployees', { query: '' }).then(res => {
            const el = document.getElementById('widgetUnitsTable');
            if (!el) return;
            const rows = res.results || [];
            if (!rows.length) {
                el.innerHTML = '<div class="sub">No units on duty.</div>';
                return;
            }
            el.innerHTML = `<table class="mdt-table"><thead><tr><th>Name</th><th>Rank</th><th>Callsign</th><th>Location</th><th>Status</th></tr></thead><tbody>
                ${rows.map(u => `<tr>
                    <td>${esc(u.name)}</td><td>${esc(u.rank)}</td><td>${esc(u.callsign)}</td>
                    <td>${esc(u.location)}</td><td><span class="badge badge-open">${esc(u.status)}</span></td>
                </tr>`).join('')}
            </tbody></table>`;
        });
    }

    document.getElementById('dashChatSend')?.addEventListener('click', () => {
        const inp = document.getElementById('dashChatInput');
        const msg = inp?.value?.trim();
        if (!msg) return;
        nui('sendChat', { message: msg }).then(() => {
            inp.value = '';
            loadDashboardWidgets();
        });
    });

    document.getElementById('dashQuickSearch')?.addEventListener('keydown', e => {
        if (e.key !== 'Enter') return;
        const q = e.target.value.trim();
        if (!q) return;
        nui('quickSearch', { query: q }).then(res => {
            const el = document.getElementById('dashQuickResults');
            if (!el) return;
            let html = '';
            (res.citizens || []).forEach(c => html += `<div class="feed-item"><div class="title">Citizen: ${esc(c.name)}</div></div>`);
            (res.vehicles || []).forEach(v => html += `<div class="feed-item"><div class="title">Vehicle: ${esc(v.plate)}</div></div>`);
            el.innerHTML = html || '<div class="sub">No results.</div>';
        });
    });

    document.getElementById('createBulletinBtn')?.addEventListener('click', () => {
        const title = prompt('Bulletin title:');
        if (!title) return;
        const content = prompt('Bulletin content:') || '';
        nui('createBulletin', { title, content }).then(() => loadDashboardWidgets());
    });

    // ── Incidents ─────────────────────────────────────────────
    function loadIncidents(query) {
        nui('getIncidents', { query: query || '' }).then(rows => {
            const list = Array.isArray(rows) ? rows : rows.results || [];
            const el = document.getElementById('incidentsGrid');
            if (!el) return;
            el.innerHTML = list.map(i => `
                <div class="charge-card" onclick="window.psViewIncident(${i.id})">
                    <div class="charge-title">INC #${i.id}: ${esc(i.title)}</div>
                    <span class="badge ${i.status === 'OPEN' ? 'badge-open' : ''}">${esc(i.status)}</span>
                    <div class="charge-range">${fmtDate(i.created_at)}</div>
                </div>`).join('') || '<div class="sub">No incidents.</div>';
        });
    }

    window.psViewIncident = function (id) {
        nui('getIncident', { id }).then(row => {
            if (!row) return;
            document.getElementById('incidentModalTitle').textContent = row.title;
            document.getElementById('incidentModalBody').innerHTML = `
                <p><strong>Status:</strong> ${esc(row.status)}</p>
                <p style="margin-top:12px;">${row.description || ''}</p>
                <p style="margin-top:12px;color:var(--text-muted);font-size:11px;">By ${esc(row.author_name)} · ${fmtDate(row.created_at)}</p>`;
            document.getElementById('incidentModal').dataset.id = id;
            document.getElementById('incidentModal').classList.add('open');
        });
    };

    document.getElementById('incidentModalClose')?.addEventListener('click', () => {
        document.getElementById('incidentModal').classList.remove('open');
    });

    document.getElementById('createIncidentBtn')?.addEventListener('click', () => {
        const title = prompt('Incident title:');
        if (!title) return;
        const description = prompt('Description:') || '';
        nui('createIncident', { title, description, tags: [], citizens: [], vehicles: [] }).then(() => loadIncidents());
    });

    document.getElementById('incidentSearchBtn')?.addEventListener('click', () => {
        loadIncidents(document.getElementById('incidentSearch')?.value);
    });

    // ── Charges DB ──────────────────────────────────────────
    function loadChargesDb() {
        const cat = document.getElementById('chargeCategoryFilter')?.value || '';
        nui('getChargesDb', { category: cat }).then(data => {
            const el = document.getElementById('chargesGrid');
            if (!el) return;
            const charges = data.charges || [];
            el.innerHTML = charges.map(c => `
                <div class="charge-card">
                    <div style="display:flex;justify-content:space-between;align-items:start;">
                        <div class="charge-title">${esc(c.title)}</div>
                        <span class="charge-class">${esc(c.classification)}</span>
                    </div>
                    <div class="charge-range">Fine: $${c.fine_min} - $${c.fine_max}<br>Sentence: ${c.sentence_min} - ${c.sentence_max} months</div>
                </div>`).join('') || '<div class="sub">No charges in this category.</div>';
        });
    }

    document.getElementById('chargeCategoryFilter')?.addEventListener('change', loadChargesDb);

    // ── Judgments ───────────────────────────────────────────
    function renderJudgmentCitizens() {
        const el = document.getElementById('judgmentCitizensList');
        if (!el) return;
        el.innerHTML = judgmentCitizens.map((c, i) => `
            <div class="j-list-item">
                <span>${esc(c.name)}<br><span style="font-size:10px;color:var(--text-muted);">${esc(c.id)}</span></span>
                <button class="btn-ghost" onclick="window.psRemoveJudgmentCitizen(${i})">✕</button>
            </div>`).join('') || '<div class="sub" style="padding:12px 16px;">No citizens selected.</div>';
        document.getElementById('judgmentCitizenCount').textContent = judgmentCitizens.length;
        updateJudgmentTotals();
    }

    window.psRemoveJudgmentCitizen = function (i) {
        judgmentCitizens.splice(i, 1);
        renderJudgmentCitizens();
    };

    function renderJudgmentCharges() {
        const el = document.getElementById('judgmentChargesList');
        if (!el) return;
        el.innerHTML = judgmentCharges.map((c, i) => `
            <div class="j-list-item" style="flex-direction:column;align-items:stretch;gap:8px;">
                <div style="display:flex;justify-content:space-between;">
                    <strong>${esc(c.title)}</strong>
                    <button class="btn-ghost" onclick="window.psRemoveJudgmentCharge(${i})">✕</button>
                </div>
                <div style="display:flex;gap:8px;">
                    <input type="number" class="search-input" style="flex:1;" value="${c.fine}" onchange="window.psUpdateJudgmentCharge(${i},'fine',this.value)" placeholder="Fine">
                    <input type="number" class="search-input" style="flex:1;" value="${c.sentence}" onchange="window.psUpdateJudgmentCharge(${i},'sentence',this.value)" placeholder="Months">
                </div>
                <div class="sub">Range: $${c.fineMin}-${c.fineMax} | ${c.sentenceMin}-${c.sentenceMax} months</div>
            </div>`).join('') || '<div class="sub" style="padding:12px 16px;">No charges selected.</div>';
        document.getElementById('judgmentChargeCount').textContent = judgmentCharges.length;
        updateJudgmentTotals();
    }

    window.psRemoveJudgmentCharge = function (i) {
        judgmentCharges.splice(i, 1);
        renderJudgmentCharges();
    };

    window.psUpdateJudgmentCharge = function (i, field, val) {
        judgmentCharges[i][field] = parseInt(val, 10) || 0;
        updateJudgmentTotals();
    };

    function updateJudgmentTotals() {
        let fine = 0, sentence = 0;
        judgmentCharges.forEach(c => { fine += c.fine || 0; sentence += c.sentence || 0; });
        const fEl = document.getElementById('judgmentTotalFine');
        const sEl = document.getElementById('judgmentTotalSentence');
        if (fEl) fEl.textContent = '$' + fine;
        if (sEl) sEl.textContent = sentence + ' months';
    }

    document.getElementById('addJudgmentCitizenBtn')?.addEventListener('click', () => {
        const name = prompt('Citizen name:');
        const id = prompt('Citizen identifier:');
        if (!name || !id) return;
        judgmentCitizens.push({ name, id });
        renderJudgmentCitizens();
    });

    document.getElementById('addJudgmentChargeBtn')?.addEventListener('click', () => {
        nui('getChargesDb', {}).then(data => {
            const charges = data.charges || [];
            if (!charges.length) return;
            const c = charges[0];
            judgmentCharges.push({
                title: c.title, fine: c.fine_min, sentence: c.sentence_min,
                fineMin: c.fine_min, fineMax: c.fine_max, sentenceMin: c.sentence_min, sentenceMax: c.sentence_max
            });
            renderJudgmentCharges();
        });
    });

    document.getElementById('issueJudgmentBtn')?.addEventListener('click', () => {
        const note = document.getElementById('judgmentNote')?.value || '';
        let totalFine = 0, totalSentence = 0;
        judgmentCharges.forEach(c => { totalFine += c.fine || 0; totalSentence += c.sentence || 0; });
        nui('issueJudgment', {
            note, totalFine, totalSentence,
            citizens: judgmentCitizens,
            charges: judgmentCharges
        }).then(res => {
            if (res.ok) {
                judgmentCitizens = [];
                judgmentCharges = [];
                renderJudgmentCitizens();
                renderJudgmentCharges();
                if (typeof showToast === 'function') showToast('Judgment issued.', 'success');
            }
        });
    });

    function loadEmployees() {
        const q = document.getElementById('employeeSearch')?.value || '';
        nui('getEmployees', { query: q }).then(res => {
            const tbody = document.getElementById('employeeTbody');
            if (!tbody) return;
            const rows = res.results || [];
            tbody.innerHTML = rows.map(e => `
                <tr>
                    <td>${esc(e.name)} <span class="badge ${e.onDuty ? 'badge-open' : ''}">${e.onDuty ? 'ON DUTY' : 'OFF DUTY'}</span></td>
                    <td>${esc(e.rank)}</td>
                    <td>${esc(e.callsign)}</td>
                    <td><span class="badge badge-active">${esc(e.status)}</span></td>
                    <td>${esc(e.location)}</td>
                    <td><button class="search-btn" style="padding:4px 10px;font-size:10px;" onclick="window.psEditEmployee('${esc(e.identifier)}','${esc(e.callsign)}')">Edit</button></td>
                </tr>`).join('') || '<tr><td colspan="6" style="text-align:center;padding:18px;color:var(--text-muted);">No employees found.</td></tr>';
        });
    }

    window.psEditEmployee = function (identifier, callsign) {
        const cs = prompt('Callsign:', callsign || '');
        if (!cs) return;
        nui('saveEmployeeMeta', { identifier, callsign: cs, statusCode: 'STATUS 1', onDuty: true }).then(() => loadEmployees());
    };

    document.getElementById('employeeSearchBtn')?.addEventListener('click', loadEmployees);

    window.loadEmployees = loadEmployees;

    function loadApplications() {
        nui('getApplications').then(res => {
            const tbody = document.getElementById('applicationsTbody');
            if (!tbody) return;
            const rows = res.results || [];
            tbody.innerHTML = rows.map(a => `
                <tr>
                    <td>${esc(a.applicant_name)}</td>
                    <td><span class="badge badge-active">${esc(a.status)}</span></td>
                    <td>${esc(a.reviewed_by || '—')}</td>
                    <td>${fmtDate(a.created_at)}</td>
                </tr>`).join('') || '<tr><td colspan="4" style="text-align:center;padding:18px;color:var(--text-muted);">No applications.</td></tr>';
        });
    }

    function loadPermissions() {
        nui('getPermissions').then(res => {
            const tbody = document.getElementById('permissionsTbody');
            if (!tbody) return;
            const rows = res.results || [];
            tbody.innerHTML = rows.map(p => `
                <tr>
                    <td>${esc(p.grade_label || p.job + ' ' + p.grade)}</td>
                    <td>${esc(p.modified_by || 'N/A')}</td>
                    <td>${fmtDate(p.updated_at)}</td>
                    <td><button class="btn-primary" style="padding:6px 12px;font-size:10px;">Edit</button></td>
                </tr>`).join('') || '<tr><td colspan="4" style="text-align:center;padding:18px;">No permission records. Grades sync on first edit.</td></tr>';
        });
    }

    function loadLogs() {
        nui('getLogs').then(res => {
            const tbody = document.getElementById('logsTbody');
            if (!tbody) return;
            const rows = res.results || [];
            tbody.innerHTML = rows.map(l => `
                <tr><td>${esc(l.action)}</td><td>${esc(l.officer_name)}</td><td>${esc(l.details)}</td><td>${fmtDate(l.created_at)}</td></tr>
            `).join('') || '<tr><td colspan="4" style="text-align:center;padding:18px;">No logs.</td></tr>';
        });
    }

    function loadGarageManagement() {
        nui('getGarageFleet', { query: document.getElementById('garageSearch')?.value || '' }).then(res => {
            const el = document.getElementById('garageMgmtGrid');
            if (!el) return;
            const rows = res.results || [];
            el.innerHTML = rows.map(v => `
                <div class="charge-card">
                    <div class="charge-title">${esc(v.label)}</div>
                    <span class="garage-status">${esc(v.status)}</span>
                    <div class="charge-range">Plate: ${esc(v.plate)}<br>Engine ${v.engine} · Body ${v.body} · Fuel ${v.fuel}%</div>
                </div>`).join('') || '<div class="sub">No fleet vehicles.</div>';
        });
    }

    document.getElementById('garageSearchBtn')?.addEventListener('click', loadGarageManagement);

    function loadEvidenceRegistry() {
        const q = document.getElementById('evidenceRegistrySearch')?.value || '';
        nui('getEvidenceRegistry', { query: q }).then(res => {
            const el = document.getElementById('evidenceRegistryGrid');
            if (!el) return;
            const rows = res.results || [];
            el.innerHTML = rows.map(e => `
                <div class="charge-card">
                    <div class="charge-title">${esc(e.title || 'Evidence #' + e.locker_number)}</div>
                    <span class="garage-status">${esc(e.status)}</span>
                    <div class="charge-range">${esc(e.evidence_type)} · ${esc(e.location)}<br>By ${esc(e.officer)}</div>
                </div>`).join('') || '<div class="sub">No evidence registered.</div>';
        });
    }

    document.getElementById('evidenceRegistrySearchBtn')?.addEventListener('click', loadEvidenceRegistry);

    // ── Notes (citizen profile) ───────────────────────────────
    window.psLoadCitizenNotes = function (identifier) {
        nui('getNotes', { targetType: 'citizen', targetId: identifier }).then(res => {
            const el = document.getElementById('citizenNotesList');
            if (!el) return;
            const notes = res.results || res || [];
            el.innerHTML = notes.map(n => `
                <div class="note-card">
                    <div style="display:flex;justify-content:space-between;">
                        <div class="note-title">${esc(n.title)}</div>
                        <button class="btn-ghost" style="padding:4px 8px;" onclick="window.psDeleteNote(${n.id},'${identifier}')">🗑</button>
                    </div>
                    <div class="note-meta">Created by: ${esc(n.author_name)} at ${fmtDate(n.created_at)}</div>
                    <div class="note-body">${esc(n.content)}</div>
                    <div style="margin-top:8px;display:flex;gap:6px;">
                        ${n.important ? '<span class="note-tag-important">IMPORTANT</span>' : ''}
                        ${n.expire_at ? `<span class="note-tag-expire">EXPIRE AT ${fmtDate(n.expire_at)}</span>` : ''}
                    </div>
                </div>`).join('') || '<div style="padding:16px;color:var(--text-muted);text-align:center;">No notes have been added yet.</div>';
        });
    };

    window.psDeleteNote = function (id, identifier) {
        nui('deleteNote', { id }).then(() => window.psLoadCitizenNotes(identifier));
    };

    document.getElementById('createCitizenNoteBtn')?.addEventListener('click', () => {
        const profile = document.getElementById('cpId');
        const id = profile?.textContent?.trim();
        if (!id || id === '—') return;
        const title = prompt('Note title:') || 'Note';
        const content = prompt('Note content:') || '';
        const important = confirm('Mark as IMPORTANT?');
        nui('createNote', { targetType: 'citizen', targetId: id, title, content, important }).then(() => window.psLoadCitizenNotes(id));
    });

    document.getElementById('registerEvidenceBtn')?.addEventListener('click', () => {
        const title = prompt('Evidence title:') || 'Evidence';
        const location = prompt('Location collected:') || '';
        const type = prompt('Type (e.g. Physical Item):') || 'Physical Item';
        nui('registerEvidence', { title, location, evidenceType: type }).then(() => loadEvidenceRegistry());
    });

    document.getElementById('incidentModalCloseBtn')?.addEventListener('click', () => {
        document.getElementById('incidentModal').classList.remove('open');
    });

    document.getElementById('incidentCloseBtn')?.addEventListener('click', () => {
        const id = document.getElementById('incidentModal').dataset.id;
        if (!id) return;
        nui('closeIncident', { id: parseInt(id, 10) }).then(() => {
            document.getElementById('incidentModal').classList.remove('open');
            loadIncidents();
        });
    });

    // ── Garage sidebar (in-world) ───────────────────────────
    window.addEventListener('message', (e) => {
        const d = e.data;
        if (d.action === 'openGarageSidebar') {
            const sidebar = document.getElementById('garageSidebar');
            sidebar.classList.add('open');
            renderGarageSidebar(d.vehicles || []);
        }
        if (d.action === 'closeGarageSidebar') {
            document.getElementById('garageSidebar')?.classList.remove('open');
        }
        if (d.action === 'openMDT') {
            setTimeout(loadDashboardWidgets, 500);
        }
    });

    function renderGarageSidebar(vehicles) {
        const el = document.getElementById('garageSidebarList');
        if (!el) return;
        el.innerHTML = vehicles.filter(v => v.stored === 1).map(v => `
            <div class="garage-vehicle-card">
                <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
                    <strong>${esc(v.label)}</strong>
                    <span class="garage-status">AVAILABLE</span>
                </div>
                <div class="sub">${esc(v.plate)}</div>
                <div class="stat-bar"><label><span>Fuel</span><span>${v.fuel}%</span></label><div class="bar bar-fuel"><span style="width:${v.fuel}%"></span></div></div>
                <div class="stat-bar"><label><span>Engine</span><span>${Math.round(v.engine/10)}%</span></label><div class="bar bar-engine"><span style="width:${Math.min(100,v.engine/10)}%"></span></div></div>
                <div class="stat-bar"><label><span>Body</span><span>${Math.round(v.body/10)}%</span></label><div class="bar bar-body"><span style="width:${Math.min(100,v.body/10)}%"></span></div></div>
                <button class="btn-primary" style="width:100%;margin-top:14px;justify-content:center;" onclick="window.psGarageTakeOut(${v.id})">🔑 Take Out</button>
            </div>`).join('') || '<div style="padding:16px;color:var(--text-muted);">No vehicles available.</div>';
    }

    window.psGarageTakeOut = function (id) {
        nui('garageTakeOut', { id });
    };

    document.getElementById('garageSidebarClose')?.addEventListener('click', () => nui('closeGarageSidebar'));

    // ── Page navigation hooks ─────────────────────────────────
    const pageLoaders = {
        dashboard: loadDashboardWidgets,
        incidents: () => loadIncidents(),
        charges: loadChargesDb,
        judgments: () => { renderJudgmentCitizens(); renderJudgmentCharges(); },
        employees: loadEmployees,
        applications: loadApplications,
        permissions: loadPermissions,
        logs: loadLogs,
        garage: loadGarageManagement,
        bolos: () => { if (typeof searchBOLOs === 'function') searchBOLOs(); },

    document.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', () => {
            const page = item.dataset.page;
            if (pageLoaders[page]) setTimeout(pageLoaders[page], 100);
        });
    });

    // Extend citizen profile open
    const origOpen = window.openCitizenProfile;
    if (typeof openCitizenProfile === 'function') {
        // hook via mutation - when cpId updates
    }

    document.addEventListener('click', e => {
        if (e.target.closest('.cp-expand-btn')) {
            setTimeout(() => {
                const id = document.getElementById('cpId')?.textContent?.trim();
                if (id && id !== '—') window.psLoadCitizenNotes(id);
            }, 300);
        }
    });

})();
