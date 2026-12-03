pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "."

Singleton {
    id: root

    readonly property string stateFilePath: Quickshell.shellPath("launcher-state.json")

    property var pinnedIds: []
    property var pinnedMap: ({})
    property var historyMap: ({})
    property int stateRevision: 0

    readonly property var rawEntries: DesktopEntries.applications ? DesktopEntries.applications.values : []

    readonly property var appList: {
        const list = [];
        const seen = {};
        const entries = root.rawEntries || [];
        for (let i = 0; i < entries.length; i++) {
            const e = entries[i];
            if (!e || e.noDisplay)
                continue;
            const name = e.name ? String(e.name).trim() : "";
            if (name.length === 0)
                continue;
            const id = e.id ? String(e.id) : name;
            if (seen[id])
                continue;
            seen[id] = true;

            let iconPath = "";
            if (e.icon && String(e.icon).length > 0)
                iconPath = Quickshell.iconPath(String(e.icon), true);
            if (iconPath.length === 0)
                iconPath = Quickshell.iconPath(id.toLowerCase(), true);

            const genericName = e.genericName ? String(e.genericName).trim() : "";
            const comment = e.comment ? String(e.comment).trim() : "";
            const description = comment.length > 0 ? comment : genericName;

            const cats = [];
            if (e.categories) {
                for (let c = 0; c < e.categories.length; c++) {
                    const cs = String(e.categories[c]).trim();
                    if (cs.length > 0)
                        cats.push(cs);
                }
            }

            const kw = [];
            if (e.keywords) {
                for (let k = 0; k < e.keywords.length; k++) {
                    const ks = String(e.keywords[k]).trim().toLowerCase();
                    if (ks.length > 0)
                        kw.push(ks);
                }
            }

            const acts = [];
            if (e.actions) {
                for (let a = 0; a < e.actions.length; a++) {
                    const act = e.actions[a];
                    if (!act || !act.name)
                        continue;
                    let actIcon = "";
                    if (act.icon && String(act.icon).length > 0)
                        actIcon = Quickshell.iconPath(String(act.icon), true);
                    acts.push({
                        id: act.id ? String(act.id) : String(a),
                        name: String(act.name),
                        iconSource: actIcon,
                        action: act
                    });
                }
            }

            list.push({
                id: id,
                name: name,
                nameLower: name.toLowerCase(),
                genericName: genericName,
                genericLower: genericName.toLowerCase(),
                description: description,
                descLower: description.toLowerCase(),
                idLower: id.toLowerCase(),
                keywordsText: kw.join(" "),
                categories: cats,
                iconSource: iconPath,
                runInTerminal: Boolean(e.runInTerminal),
                actions: acts,
                entry: e
            });
        }
        list.sort((a, b) => a.nameLower.localeCompare(b.nameLower));
        return list;
    }

    function rebuildPinnedMap(ids: var): void {
        const map = {};
        for (let i = 0; i < ids.length; i++)
            map[ids[i]] = true;
        pinnedMap = map;
    }

    function isPinned(appId: string): bool {
        return Boolean(pinnedMap[appId]);
    }

    function togglePin(appId: string): void {
        const next = pinnedIds.slice();
        const idx = next.indexOf(appId);
        if (idx >= 0)
            next.splice(idx, 1);
        else
            next.push(appId);
        pinnedIds = next;
        rebuildPinnedMap(next);
        stateRevision += 1;
        saveStateTimer.restart();
    }

    function recordLaunch(appId: string): void {
        const next = Object.assign({}, historyMap);
        const prev = next[appId] || { count: 0, lastUsed: 0 };
        next[appId] = {
            count: (prev.count || 0) + 1,
            lastUsed: Date.now()
        };
        historyMap = next;
        stateRevision += 1;
        saveStateTimer.restart();
    }

    function clearHistory(): void {
        historyMap = ({});
        stateRevision += 1;
        saveStateTimer.restart();
    }

    function frecencyBoost(appId: string, nowMs: real): real {
        if (!Config.launcher.prioritizeFrequent)
            return 0;
        const h = historyMap[appId];
        if (!h)
            return 0;
        const countScore = Math.min(60, (h.count || 0) * 6);
        const ageHours = Math.max(0, (nowMs - (h.lastUsed || 0)) / 3600000.0);
        const recencyScore = ageHours < 1 ? 35 : (ageHours < 24 ? 22 : (ageHours < 168 ? 10 : 3));
        return countScore + recencyScore;
    }

    function matchScore(app: var, tokens: var): real {
        let total = 0;
        for (let i = 0; i < tokens.length; i++) {
            const t = tokens[i];
            let tokenScore = 0;
            if (app.nameLower === t) {
                tokenScore = 220;
            } else if (app.nameLower.startsWith(t)) {
                tokenScore = 160;
            } else {
                const nameIdx = app.nameLower.indexOf(t);
                if (nameIdx > 0) {
                    const prevCh = app.nameLower.charAt(nameIdx - 1);
                    const boundary = prevCh === " " || prevCh === "-" || prevCh === "_" || prevCh === ".";
                    tokenScore = boundary ? 125 : 95;
                } else if (app.genericLower.startsWith(t)) {
                    tokenScore = 75;
                } else if (app.genericLower.indexOf(t) !== -1) {
                    tokenScore = 55;
                } else if (app.idLower.indexOf(t) !== -1) {
                    tokenScore = 50;
                } else if (app.keywordsText.indexOf(t) !== -1) {
                    tokenScore = 42;
                } else if (app.descLower.indexOf(t) !== -1) {
                    tokenScore = 30;
                } else {
                    // Subsequence fuzzy check on app name
                    let qi = 0;
                    let lastHit = -1;
                    let streak = 0;
                    for (let ni = 0; ni < app.nameLower.length && qi < t.length; ni++) {
                        if (app.nameLower.charAt(ni) === t.charAt(qi)) {
                            if (lastHit === ni - 1)
                                streak += 1;
                            lastHit = ni;
                            qi += 1;
                        }
                    }
                    if (qi === t.length)
                        tokenScore = 18 + Math.min(18, streak * 4);
                    else
                        return -1;
                }
            }
            total += tokenScore;
        }
        return total;
    }

    function queryApps(queryText: string): var {
        const rev = stateRevision; // Bind reactive dependency on state updates
        void(rev);

        const q = String(queryText || "").trim().toLowerCase();
        const tokens = q.length > 0 ? q.split(/\s+/).filter(t => t.length > 0) : [];
        const showPinned = Config.launcher.showPinnedSection;
        const nowMs = Date.now();
        const results = [];

        for (let i = 0; i < appList.length; i++) {
            const app = appList[i];
            const pinned = isPinned(app.id);
            const h = historyMap[app.id];
            const boost = frecencyBoost(app.id, nowMs);

            if (tokens.length === 0) {
                const sectionRank = (showPinned && pinned) ? 2 : (boost > 0 ? 1 : 0);
                results.push({
                    app: app,
                    pinned: pinned,
                    launchCount: h ? (h.count || 0) : 0,
                    lastUsed: h ? (h.lastUsed || 0) : 0,
                    sectionRank: sectionRank,
                    score: sectionRank * 1000 + boost
                });
            } else {
                const m = matchScore(app, tokens);
                if (m < 0)
                    continue;
                results.push({
                    app: app,
                    pinned: pinned,
                    launchCount: h ? (h.count || 0) : 0,
                    lastUsed: h ? (h.lastUsed || 0) : 0,
                    sectionRank: pinned ? 1 : 0,
                    score: m + (pinned ? 30 : 0) + boost * 0.45
                });
            }
        }

        results.sort((a, b) => {
            if (b.score !== a.score)
                return b.score - a.score;
            if (b.lastUsed !== a.lastUsed)
                return b.lastUsed - a.lastUsed;
            return a.app.nameLower.localeCompare(b.app.nameLower);
        });

        return results;
    }

    function launchApp(app: var): void {
        if (!app || !app.entry)
            return;
        recordLaunch(app.id);
        ShellState.closeLauncher();

        const entry = app.entry;
        if (entry.runInTerminal && entry.command && entry.command.length > 0) {
            const cmd = ["kitty"];
            if (entry.workingDirectory && String(entry.workingDirectory).length > 0) {
                cmd.push("--directory");
                cmd.push(String(entry.workingDirectory));
            }
            cmd.push("--");
            for (let i = 0; i < entry.command.length; i++) {
                const arg = String(entry.command[i]);
                if (/^%[fFuUdDnNickvm]$/.test(arg))
                    continue;
                cmd.push(arg.replace(/%%/g, "%"));
            }
            Quickshell.execDetached(cmd);
        } else {
            entry.execute();
        }
    }

    function launchAction(app: var, actionItem: var): void {
        if (!app || !actionItem || !actionItem.action)
            return;
        recordLaunch(app.id);
        ShellState.closeLauncher();
        actionItem.action.execute();
    }

    Timer {
        id: saveStateTimer
        interval: 150
        repeat: false
        onTriggered: {
            const payload = JSON.stringify({
                pinned: root.pinnedIds,
                history: root.historyMap
            }, null, 2);
            stateFile.setText(payload);
        }
    }

    FileView {
        id: stateFile
        path: root.stateFilePath
        atomicWrites: true
        printErrors: false

        onLoaded: {
            try {
                const raw = text();
                if (raw && raw.trim().length > 0) {
                    const parsed = JSON.parse(raw);
                    root.pinnedIds = Array.isArray(parsed.pinned) ? parsed.pinned : [];
                    root.rebuildPinnedMap(root.pinnedIds);
                    root.historyMap = parsed.history && typeof parsed.history === "object" ? parsed.history : ({});
                    root.stateRevision += 1;
                }
            } catch (e) {
                console.warn("Launcher state parse error:", e);
            }
        }
        onLoadFailed: err => {
            if (err !== FileViewError.FileNotFound)
                console.warn("Launcher state load error:", err);
        }
        onSaveFailed: err => {
            console.warn("Launcher state save error:", err);
        }
    }
}
