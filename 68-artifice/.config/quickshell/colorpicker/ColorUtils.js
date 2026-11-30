.pragma library

function clamp(v, min, max) {
    return Math.max(min, Math.min(v, max));
}

function componentToHex(c) {
    var hex = Math.round(clamp(c, 0, 255)).toString(16);
    return hex.length === 1 ? "0" + hex : hex;
}

function rgbToHex(r, g, b, upper) {
    var str = "#" + componentToHex(r) + componentToHex(g) + componentToHex(b);
    return upper ? str.toUpperCase() : str.toLowerCase();
}

function rgbToRgbString(r, g, b) {
    return "rgb(" + Math.round(r) + ", " + Math.round(g) + ", " + Math.round(b) + ")";
}

function rgbaToRgbaString(r, g, b, a) {
    var alphaStr = (a / 255).toFixed(2).replace(/\.?0+$/, "");
    if (alphaStr === "" || alphaStr === "0") alphaStr = "0";
    return "rgba(" + Math.round(r) + ", " + Math.round(g) + ", " + Math.round(b) + ", " + alphaStr + ")";
}

function rgbToHslString(r, g, b) {
    var rNorm = r / 255, gNorm = g / 255, bNorm = b / 255;
    var max = Math.max(rNorm, gNorm, bNorm), min = Math.min(rNorm, gNorm, bNorm);
    var h = 0, s = 0, l = (max + min) / 2;

    if (max !== min) {
        var d = max - min;
        s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
        if (max === rNorm) h = (gNorm - bNorm) / d + (gNorm < bNorm ? 6 : 0);
        else if (max === gNorm) h = (bNorm - rNorm) / d + 2;
        else if (max === bNorm) h = (rNorm - gNorm) / d + 4;
        h /= 6;
    }

    return "hsl(" + Math.round(h * 360) + ", " + Math.round(s * 100) + "%, " + Math.round(l * 100) + "%)";
}

function rgbaToHslaString(r, g, b, a) {
    var rNorm = r / 255, gNorm = g / 255, bNorm = b / 255;
    var max = Math.max(rNorm, gNorm, bNorm), min = Math.min(rNorm, gNorm, bNorm);
    var h = 0, s = 0, l = (max + min) / 2;

    if (max !== min) {
        var d = max - min;
        s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
        if (max === rNorm) h = (gNorm - bNorm) / d + (gNorm < bNorm ? 6 : 0);
        else if (max === gNorm) h = (bNorm - rNorm) / d + 2;
        else if (max === bNorm) h = (rNorm - gNorm) / d + 4;
        h /= 6;
    }

    var alphaStr = (a / 255).toFixed(2).replace(/\.?0+$/, "");
    if (alphaStr === "" || alphaStr === "0") alphaStr = "0";
    return "hsla(" + Math.round(h * 360) + ", " + Math.round(s * 100) + "%, " + Math.round(l * 100) + "%, " + alphaStr + ")";
}

function rgbToHsvString(r, g, b) {
    var rNorm = r / 255, gNorm = g / 255, bNorm = b / 255;
    var max = Math.max(rNorm, gNorm, bNorm), min = Math.min(rNorm, gNorm, bNorm);
    var h = 0, v = max;
    var d = max - min;
    var s = max === 0 ? 0 : d / max;

    if (max !== min) {
        if (max === rNorm) h = (gNorm - bNorm) / d + (gNorm < bNorm ? 6 : 0);
        else if (max === gNorm) h = (bNorm - rNorm) / d + 2;
        else if (max === bNorm) h = (rNorm - gNorm) / d + 4;
        h /= 6;
    }

    return "hsv(" + Math.round(h * 360) + ", " + Math.round(s * 100) + "%, " + Math.round(v * 100) + "%)";
}

function rgbToCmykString(r, g, b) {
    var rNorm = r / 255, gNorm = g / 255, bNorm = b / 255;
    var k = 1 - Math.max(rNorm, gNorm, bNorm);
    if (k >= 0.999) {
        return "cmyk(0%, 0%, 0%, 100%)";
    }
    var c = (1 - rNorm - k) / (1 - k);
    var m = (1 - gNorm - k) / (1 - k);
    var y = (1 - bNorm - k) / (1 - k);

    return "cmyk(" + Math.round(c * 100) + "%, " + Math.round(m * 100) + "%, " + Math.round(y * 100) + "%, " + Math.round(k * 100) + "%)";
}

var FORMAT_COUNT = 8;

function getFormatLabel(formatIndex) {
    switch (formatIndex % FORMAT_COUNT) {
        case 0: return "HEX";
        case 1: return "hex";
        case 2: return "RGB";
        case 3: return "RGBA";
        case 4: return "HSL";
        case 5: return "HSLA";
        case 6: return "HSV";
        case 7: return "CMYK";
        default: return "HEX";
    }
}

function formatColor(r, g, b, a, formatIndex) {
    var idx = (formatIndex % FORMAT_COUNT + FORMAT_COUNT) % FORMAT_COUNT;
    switch (idx) {
        case 0: return rgbToHex(r, g, b, true);
        case 1: return rgbToHex(r, g, b, false);
        case 2: return rgbToRgbString(r, g, b);
        case 3: return rgbaToRgbaString(r, g, b, a);
        case 4: return rgbToHslString(r, g, b);
        case 5: return rgbaToHslaString(r, g, b, a);
        case 6: return rgbToHsvString(r, g, b);
        case 7: return rgbToCmykString(r, g, b);
        default: return rgbToHex(r, g, b, true);
    }
}
