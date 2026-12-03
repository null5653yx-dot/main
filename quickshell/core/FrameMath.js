.pragma library

function innerRoundedRectSvg(x, y, w, h, radius) {
    const r = Math.max(0, Math.min(radius, w / 2, h / 2));
    if (r <= 0.1)
        return `M ${x} ${y} L ${x + w} ${y} L ${x + w} ${y + h} L ${x} ${y + h} Z`;
    return `M ${x + r} ${y} `
        + `L ${x + w - r} ${y} `
        + `A ${r} ${r} 0 0 1 ${x + w} ${y + r} `
        + `L ${x + w} ${y + h - r} `
        + `A ${r} ${r} 0 0 1 ${x + w - r} ${y + h} `
        + `L ${x + r} ${y + h} `
        + `A ${r} ${r} 0 0 1 ${x} ${y + h - r} `
        + `L ${x} ${y + r} `
        + `A ${r} ${r} 0 0 1 ${x + r} ${y} Z`;
}

function frameRingSvg(outerW, outerH, innerX, innerY, innerW, innerH, radius) {
    return `M 0 0 L ${outerW} 0 L ${outerW} ${outerH} L 0 ${outerH} Z `
        + innerRoundedRectSvg(innerX, innerY, innerW, innerH, radius);
}
