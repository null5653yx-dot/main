.pragma library

function formatDuration(seconds) {
    const totalMin = Math.max(0, Math.round(seconds / 60));
    const hrs = Math.floor(totalMin / 60);
    const mins = totalMin % 60;
    if (hrs > 0)
        return `${hrs}h ${mins}m`;
    return `${mins}m`;
}

function batteryIconGlyph(pct, isCharging) {
    if (isCharging)
        return "\uf0e7";
    if (pct >= 90) return "\uf240";
    if (pct >= 65) return "\uf241";
    if (pct >= 40) return "\uf242";
    if (pct >= 15) return "\uf243";
    return "\uf244";
}

function volumeIconGlyph(pct, isMuted) {
    if (isMuted) return "\ueee8";
    if (pct <= 0) return "\uf026";
    if (pct < 50) return "\uf027";
    return "\uf028";
}

function clamp(val, minVal, maxVal) {
    return Math.max(minVal, Math.min(maxVal, val));
}

function normalizeHex(hex, fallback) {
    const clean = String(hex || "").replace("#", "").toLowerCase();
    if (clean.length >= 6 && /^[0-9a-f]{6}/.test(clean))
        return "#" + clean.slice(0, 6);
    return fallback || "#000000";
}

function toHyprRgba(hex, alphaHex) {
    const clean = String(hex || "").replace("#", "").toLowerCase();
    if (clean.length === 8 && /^[0-9a-f]{8}$/.test(clean))
        return `rgba(${clean})`;
    const base = normalizeHex(hex, "#88c0d0").slice(1);
    return `rgba(${base}${alphaHex})`;
}

function toMakoColor(hex, alpha) {
    const base = normalizeHex(hex, "#121720").slice(1);
    const a = Math.max(0, Math.min(255, Math.round(alpha * 255)));
    return `#${base}${a.toString(16).padStart(2, "0")}`;
}
