pragma ComponentBehavior: Bound

import QtQuick
import "../../core"

Item {
    id: root

    property bool active: false
    readonly property string mode: Config.dashboard.asciiAnim
    readonly property real backdropOpacity: Config.dashboard.asciiOpacity
    readonly property bool isRunning: active && mode !== "none" && backdropOpacity > 0.01 && width > 40 && height > 40

    visible: mode !== "none" && backdropOpacity > 0.01

    TextMetrics {
        id: metrics
        font.family: Theme.fontMono
        font.pixelSize: 13
        text: "M"
    }

    readonly property real cellW: Math.max(7, metrics.advanceWidth)
    readonly property real cellH: Math.max(14, metrics.height * 1.18)
    readonly property int cols: Math.max(24, Math.floor((width - 16) / cellW))
    readonly property int rows: Math.max(10, Math.floor((height - 16) / cellH))

    readonly property string rainGlyphs: "01アイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワヲン#$%&*+:"
    readonly property var starDimGlyphs: [" ", ".", "·", "+", "*", "+", "·", "."]
    readonly property var starAltGlyphs: [" ", "·", "+", "∗", "✧", "∗", "+", "·"]
    readonly property var sakuraSyms: ["✿", "❀", "❁", "✾", "✽", "*", "˚", "·"]

    property int tick: 0
    property var _baseBuf: []
    property var _altBuf: []
    property var _hiBuf: []
    property var _koiList: []
    property var _ripples: []
    property var _lilies: []
    property var _bubbles: []
    property var _stars: []
    property var _meteors: []
    property var _drops: []
    property var _petals: []
    property var _spray: []
    property int _initCols: 0
    property int _initRows: 0
    property string _initMode: ""
    property bool _resetQueued: false

    function scheduleReset(): void {
        if (!active || mode === "none") {
            _initMode = "";
            return;
        }
        if (!_resetQueued) {
            _resetQueued = true;
            Qt.callLater(() => {
                root._resetQueued = false;
                if (root.isRunning)
                    root.resetScene();
            });
        }
    }

    onColsChanged: scheduleReset()
    onRowsChanged: scheduleReset()
    onModeChanged: scheduleReset()
    onIsRunningChanged: {
        if (isRunning) {
            if (_initMode !== mode || _initCols !== cols || _initRows !== rows)
                resetScene();
            else
                renderFrame();
        }
    }

    function rand(minVal: real, maxVal: real): real {
        return minVal + Math.random() * (maxVal - minVal);
    }

    function allocGrid(): var {
        const g = new Array(rows);
        for (let r = 0; r < rows; r++)
            g[r] = new Array(cols).fill(" ");
        return g;
    }

    function clearGrid(g: var): void {
        for (let r = 0; r < rows; r++)
            g[r].fill(" ");
    }

    function ensureBuffers(): void {
        if (_baseBuf.length !== rows || (_baseBuf[0] && _baseBuf[0].length !== cols)) {
            _baseBuf = allocGrid();
            _altBuf = allocGrid();
            _hiBuf = allocGrid();
        }
    }

    function resetScene(): void {
        _initCols = cols;
        _initRows = rows;
        _initMode = mode;
        tick = 0;
        ensureBuffers();

        if (mode === "koi") {
            const koiCount = Math.max(5, Math.min(10, Math.floor(rows / 3)));
            const list = [];
            for (let i = 0; i < koiCount; i++) {
                const dir = i % 2 === 0 ? 1 : -1;
                const size = i % 3; // 0 = large 3-row koi, 1 = medium koi, 2 = darting baby koi
                list.push({
                    x: rand(0, cols),
                    baseY: Math.max(2, Math.min(rows - 3, Math.floor(((i + 0.5) / koiCount) * rows))),
                    dir: dir,
                    speed: size === 2 ? rand(0.42, 0.72) : rand(0.24, 0.48),
                    phase: rand(0, Math.PI * 2),
                    amp: size === 2 ? rand(0.6, 1.3) : rand(1.0, 2.2),
                    size: size,
                    layer: i % 3 // 0 -> accent, 1 -> alt, 2 -> base
                });
            }
            _koiList = list;

            const lilyCount = Math.max(3, Math.floor(cols / 28));
            const lilies = [];
            for (let l = 0; l < lilyCount; l++) {
                lilies.push({
                    x: Math.floor(rand(4, Math.max(6, cols - 10))),
                    y: Math.floor(rand(2, Math.max(4, rows - 3))),
                    phase: rand(0, Math.PI * 2),
                    bloom: l % 2 === 0
                });
            }
            _lilies = lilies;
            _ripples = [];
            _bubbles = [];
        } else if (mode === "stars") {
            const count = Math.max(45, Math.floor((cols * rows) / 16));
            const stars = [];
            for (let i = 0; i < count; i++) {
                stars.push({
                    x: Math.floor(rand(0, cols)),
                    y: Math.floor(rand(0, rows)),
                    phase: rand(0, 16),
                    speed: rand(0.06, 0.25),
                    tier: i % 7 === 0 ? 2 : (i % 3 === 0 ? 1 : 0) // 2=hero flare, 1=alt, 0=dim
                });
            }
            _stars = stars;
            _meteors = [];
        } else if (mode === "rain") {
            const glyphs = rainGlyphs;
            const drops = [];
            for (let c = 0; c < cols; c++) {
                if (c % 2 === 1 && Math.random() < 0.45)
                    continue;
                const depth = c % 3 === 0 ? 1 : 0; // 1 = foreground fast, 0 = background slow
                drops.push({
                    col: c,
                    y: rand(-rows, rows),
                    speed: depth === 1 ? rand(0.45, 0.95) : rand(0.20, 0.45),
                    len: Math.floor(rand(6, Math.max(8, rows * (depth === 1 ? 0.55 : 0.35)))),
                    seed: Math.floor(rand(0, glyphs.length)),
                    depth: depth
                });
            }
            _drops = drops;
        } else if (mode === "waves") {
            _spray = [];
        } else if (mode === "sakura") {
            const count = Math.max(36, Math.floor((cols * rows) / 24));
            const petals = [];
            const syms = sakuraSyms;
            for (let i = 0; i < count; i++) {
                petals.push({
                    x: rand(0, cols),
                    y: rand(0, rows),
                    vy: rand(0.12, 0.34),
                    vx: rand(0.10, 0.32),
                    phase: rand(0, Math.PI * 2),
                    freq: rand(0.06, 0.14),
                    sym: syms[i % syms.length],
                    layer: i % 3
                });
            }
            _petals = petals;
        }

        if (mode !== "none")
            renderFrame();
    }

    function putStr(grid: var, x: int, y: int, str: string): void {
        if (y < 0 || y >= rows) return;
        for (let i = 0; i < str.length; i++) {
            const cx = x + i;
            if (cx >= 0 && cx < cols && str[i] !== " ")
                grid[y][cx] = str[i];
        }
    }

    function gridToText(grid: var): string {
        const out = new Array(rows);
        for (let r = 0; r < rows; r++)
            out[r] = grid[r].join("");
        return out.join("\n");
    }

    function stepAndRender(): void {
        tick++;
        renderFrame();
    }

    function renderFrame(): void {
        if (cols <= 0 || rows <= 0 || mode === "none")
            return;

        if (_initMode !== mode || _initCols !== cols || _initRows !== rows) {
            resetScene();
            return;
        }

        ensureBuffers();
        clearGrid(_baseBuf);
        clearGrid(_altBuf);
        clearGrid(_hiBuf);
        const base = _baseBuf;
        const hi = _hiBuf;
        const alt = _altBuf;

        if (mode === "koi") {
            // Subtle drifting pond currents
            for (let r = 0; r < rows; r += 2) {
                for (let c = (r * 5) % 9; c < cols; c += 11) {
                    const waveX = Math.floor((c + tick * 0.12) % cols);
                    const phase = (tick + c * 2 + r * 3) % 30;
                    if (phase < 5)
                        base[r][waveX] = "~";
                    else if (phase === 14)
                        base[r][waveX] = "·";
                }
            }

            // Expanding concentric water ripples
            if (_ripples.length < 4 && tick % 18 === 0 && Math.random() < 0.75) {
                _ripples.push({
                    x: Math.floor(rand(6, Math.max(8, cols - 6))),
                    y: Math.floor(rand(3, Math.max(5, rows - 3))),
                    age: 0,
                    maxAge: 16
                });
            }
            for (let rp = _ripples.length - 1; rp >= 0; rp--) {
                const rObj = _ripples[rp];
                const rad = Math.floor(rObj.age * 0.45);
                if (rad === 0) {
                    putStr(alt, rObj.x, rObj.y, "°");
                } else {
                    putStr(base, rObj.x - rad - 1, rObj.y, "(");
                    putStr(base, rObj.x + rad + 1, rObj.y, ")");
                    if (rad >= 2) {
                        putStr(base, rObj.x - 1, rObj.y - 1, ".-.");
                        putStr(base, rObj.x - 1, rObj.y + 1, "`-´");
                    }
                }
                rObj.age++;
                if (rObj.age > rObj.maxAge)
                    _ripples.splice(rp, 1);
            }

            // Floating lily pads & lotus blossoms
            for (let l = 0; l < _lilies.length; l++) {
                const pad = _lilies[l];
                const bobY = Math.max(0, Math.min(rows - 1, Math.round(pad.y + Math.sin(tick * 0.06 + pad.phase) * 0.4)));
                putStr(base, pad.x, bobY, "(   )");
                if (pad.bloom)
                    putStr(alt, pad.x + 2, bobY, "✿");
                else
                    putStr(base, pad.x + 2, bobY, "·");
            }

            // Swimming koi fish (multi-row detailed sprites + wakes + bubbles)
            for (let i = 0; i < _koiList.length; i++) {
                const k = _koiList[i];
                k.x += k.dir * k.speed;
                if (k.dir > 0 && k.x > cols + 18) k.x = -18;
                if (k.dir < 0 && k.x < -18) k.x = cols + 18;

                const wag = Math.floor((tick + i * 3) / 4) % 2 === 0;
                const fy = Math.max(1, Math.min(rows - 2, Math.round(k.baseY + Math.sin(tick * 0.10 + k.phase) * k.amp)));
                const fx = Math.round(k.x);
                const target = k.layer === 0 ? hi : (k.layer === 1 ? alt : base);

                if (k.size === 0) {
                    // Large 3-row ornate koi
                    if (k.dir > 0) {
                        putStr(base, fx + 4, fy - 1, wag ? "_.-~" : "~-._");
                        putStr(target, fx, fy, wag ? "><(((º>" : ">~(((º>");
                        putStr(base, fx + 4, fy + 1, wag ? "`-._" : "_.-´");
                    } else {
                        putStr(base, fx + 1, fy - 1, wag ? "~-._" : "_.-~");
                        putStr(target, fx, fy, wag ? "<º)))><" : "<º)))~<");
                        putStr(base, fx + 1, fy + 1, wag ? "_.-´" : "`-._");
                    }
                } else if (k.size === 1) {
                    // Medium koi
                    const sp = k.dir > 0
                        ? (wag ? "><(((*>" : ">-(((*>")
                        : (wag ? "<*)))><" : "<*)))-<");
                    putStr(target, fx, fy, sp);
                } else {
                    // Darting baby koi
                    const sp = k.dir > 0
                        ? (wag ? ">°>" : "-°>")
                        : (wag ? "<°<" : "<°-");
                    putStr(target, fx, fy, sp);
                }

                // Wake trail
                const tailX = k.dir > 0 ? fx - 3 : fx + (k.size === 0 ? 9 : 8);
                if ((tick + i) % 2 === 0)
                    putStr(base, tailX, fy, "~");
                if ((tick + i) % 5 === 0 && _bubbles.length < 14) {
                    _bubbles.push({
                        x: fx + (k.dir > 0 ? 6 : 0),
                        y: fy,
                        vy: rand(0.15, 0.30),
                        life: 10
                    });
                }
            }

            // Rising bubbles
            for (let b = _bubbles.length - 1; b >= 0; b--) {
                const bub = _bubbles[b];
                const by = Math.round(bub.y);
                if (by >= 0 && by < rows && bub.x >= 0 && bub.x < cols)
                    alt[by][bub.x] = bub.life > 5 ? "o" : "°";
                bub.y -= bub.vy;
                bub.life--;
                if (bub.life <= 0)
                    _bubbles.splice(b, 1);
            }
        } else if (mode === "stars") {
            // Drifting diagonal Milky Way / nebula dust band
            for (let r = 0; r < rows; r++) {
                const bandCenter = cols * 0.25 + (r / Math.max(1, rows)) * cols * 0.55;
                for (let c = 0; c < cols; c += 2) {
                    const dist = Math.abs(c - bandCenter + Math.sin(r * 0.4 + tick * 0.03) * 6);
                    if (dist < 10 && ((c * 7 + r * 13 + Math.floor(tick * 0.15)) % 17 === 0))
                        base[r][c] = dist < 4 ? ":" : "·";
                }
            }

            // Multi-tier twinkling starfield + hero diffraction flares
            const dimGlyphs = starDimGlyphs;
            const altGlyphs = starAltGlyphs;
            for (let i = 0; i < _stars.length; i++) {
                const s = _stars[i];
                s.phase += s.speed;
                const idx = Math.floor(s.phase) % dimGlyphs.length;
                if (s.tier === 2) {
                    const phaseMod = idx;
                    if (phaseMod === 4) {
                        putStr(hi, s.x - 1, s.y, "-✦-");
                        putStr(alt, s.x, s.y - 1, "|");
                        putStr(alt, s.x, s.y + 1, "|");
                    } else if (phaseMod === 3 || phaseMod === 5) {
                        putStr(hi, s.x, s.y, "✦");
                    } else if (phaseMod >= 2 && phaseMod <= 6) {
                        putStr(alt, s.x, s.y, "+");
                    }
                } else if (s.tier === 1) {
                    const g = altGlyphs[idx];
                    if (g !== " " && s.y >= 0 && s.y < rows && s.x >= 0 && s.x < cols)
                        alt[s.y][s.x] = g;
                } else {
                    const g = dimGlyphs[idx];
                    if (g !== " " && s.y >= 0 && s.y < rows && s.x >= 0 && s.x < cols)
                        base[s.y][s.x] = g;
                }
            }

            // Shooting stars with glowing multi-char tails
            if (_meteors.length < 2 && tick % 26 === 0 && Math.random() < 0.75) {
                _meteors.push({
                    x: rand(cols * 0.05, cols * 0.70),
                    y: rand(0, rows * 0.40),
                    vx: rand(1.4, 2.2),
                    vy: rand(0.45, 0.75),
                    life: 18
                });
            }
            for (let m = _meteors.length - 1; m >= 0; m--) {
                const met = _meteors[m];
                const mx = Math.round(met.x);
                const my = Math.round(met.y);
                putStr(base, mx - 6, my - 2, "·");
                putStr(base, mx - 4, my - 1, "··");
                putStr(alt, mx - 2, my, "=-");
                putStr(hi, mx, my, "★");
                met.x += met.vx;
                met.y += met.vy;
                met.life--;
                if (met.life <= 0 || mx > cols + 6 || my >= rows)
                    _meteors.splice(m, 1);
            }
        } else if (mode === "rain") {
            const glyphs = rainGlyphs;
            for (let i = 0; i < _drops.length; i++) {
                const d = _drops[i];
                d.y += d.speed;
                if (d.y - d.len > rows) {
                    d.y = rand(-10, 0);
                    d.speed = d.depth === 1 ? rand(0.45, 0.95) : rand(0.20, 0.45);
                }
                if (d.col < 0 || d.col >= cols)
                    continue;
                const headY = Math.floor(d.y);
                for (let t = 0; t < d.len; t++) {
                    const ry = headY - t;
                    if (ry < 0 || ry >= rows) continue;
                    const shimmer = ((tick + ry * 3 + d.col) % 19 === 0) ? tick : 0;
                    const ch = glyphs[(d.seed + ry * 5 + shimmer) % glyphs.length];
                    if (t === 0)
                        hi[ry][d.col] = ch;
                    else if (t <= 2 && d.depth === 1)
                        alt[ry][d.col] = ch;
                    else
                        base[ry][d.col] = ch;
                }
            }
        } else if (mode === "waves") {
            const waveRows = Math.max(4, Math.floor(rows / 3));
            const moonCol = Math.floor(cols * 0.72);
            for (let w = 0; w < waveRows; w++) {
                const centerY = Math.floor(((w + 0.6) / waveRows) * rows);
                const dir = w % 2 === 0 ? 1 : -1;
                const speed = dir * (0.13 + w * 0.025);
                const freq = 0.14 + (w % 3) * 0.04;
                for (let c = 0; c < cols; c++) {
                    const wave = Math.sin(c * freq + tick * speed + w * 1.9) * 1.6
                        + Math.cos(c * 0.07 - tick * speed * 0.6) * 0.6;
                    const ry = Math.round(centerY + wave);
                    if (ry >= 0 && ry < rows) {
                        const nearMoon = Math.abs(c - moonCol) < 6 + Math.sin(tick * 0.15 + w) * 3;
                        const crest = wave < -1.1;
                        if (crest) {
                            hi[ry][c] = ((c + tick) % 3 === 0) ? "^" : "≈";
                            if (Math.random() < 0.02 && _spray.length < 18) {
                                _spray.push({ x: c, y: ry - 1, vy: -0.35, vx: dir * 0.25, life: 7 });
                            }
                        } else if (nearMoon && ((c + tick + w) % 3 === 0)) {
                            alt[ry][c] = "*";
                        } else {
                            const target = w % 2 === 0 ? alt : base;
                            target[ry][c] = ((c + tick) % 4 === 0) ? "∼" : "~";
                        }
                    }
                }
            }
            for (let sp = _spray.length - 1; sp >= 0; sp--) {
                const p = _spray[sp];
                const px = Math.round(p.x);
                const py = Math.round(p.y);
                if (px >= 0 && px < cols && py >= 0 && py < rows)
                    hi[py][px] = p.life > 3 ? "°" : "·";
                p.x += p.vx;
                p.y += p.vy;
                p.vy += 0.10;
                p.life--;
                if (p.life <= 0)
                    _spray.splice(sp, 1);
            }
        } else if (mode === "sakura") {
            const gust = Math.sin(tick * 0.04) * 0.35 + 0.15;
            for (let i = 0; i < _petals.length; i++) {
                const p = _petals[i];
                p.y += p.vy;
                p.x += p.vx + gust + Math.sin(tick * p.freq + p.phase) * 0.38;
                if (p.y >= rows) {
                    p.y = -1;
                    p.x = rand(0, cols);
                }
                if (p.x >= cols) p.x -= cols;
                if (p.x < 0) p.x += cols;
                const px = Math.floor(p.x);
                const py = Math.floor(p.y);
                if (px >= 0 && px < cols && py >= 0 && py < rows) {
                    if (p.layer === 0)
                        hi[py][px] = p.sym;
                    else if (p.layer === 1)
                        alt[py][px] = p.sym;
                    else
                        base[py][px] = p.sym;
                }
            }

            // Subtle drifting ground mist wisps
            const mistRow = rows - 1;
            for (let c = 0; c < cols; c += 3) {
                const mx = Math.floor((c + tick * 0.25) % cols);
                if ((c + Math.floor(tick * 0.2)) % 9 === 0)
                    base[mistRow][mx] = "~";
            }
        }

        baseText.text = gridToText(base);
        altText.text = gridToText(alt);
        accentText.text = gridToText(hi);
    }

    Timer {
        interval: 80
        repeat: true
        running: root.isRunning
        onTriggered: root.stepAndRender()
    }

    Text {
        id: baseText
        anchors.fill: parent
        anchors.margins: 8
        textFormat: Text.PlainText
        font.family: Theme.fontMono
        font.pixelSize: 13
        lineHeight: 1.18
        color: Theme.textSecondary
        opacity: root.backdropOpacity * 0.78
        clip: true
    }

    Text {
        id: altText
        anchors.fill: parent
        anchors.margins: 8
        textFormat: Text.PlainText
        font.family: Theme.fontMono
        font.pixelSize: 13
        lineHeight: 1.18
        color: Theme.accentAlt
        opacity: Math.min(1.0, root.backdropOpacity * 1.05)
        clip: true
    }

    Text {
        id: accentText
        anchors.fill: parent
        anchors.margins: 8
        textFormat: Text.PlainText
        font.family: Theme.fontMono
        font.pixelSize: 13
        lineHeight: 1.18
        color: Theme.accent
        opacity: Math.min(1.0, root.backdropOpacity * 1.30)
        clip: true
    }
}
