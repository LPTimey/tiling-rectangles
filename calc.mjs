
export const epsilon = 0.0001;

Math.cot = (angleRad) => Math.cos(angleRad) / Math.sin(angleRad);
Math.square = (x) => x * x;

export function lineLen(p1, p2) {
    return Math.hypot(p1.x - p2.x, p1.y - p2.y);
}

export function parLineDist(line1, line2) {
    const { x: x1, y: y1 } = line1.start;
    const { x: x2, y: y2 } = line1.end;
    const { x: x3, y: y3 } = line2.start;

    const dx = x2 - x1;
    const dy = y2 - y1;
    const vx = x3 - x1;
    const vy = y3 - y1;

    return Math.abs(dx * vy - dy * vx) / Math.hypot(dx, dy);
}

export function getInnerSize({ width = 500, height = 500, angleRad = 0, inlineRep = 0, blockRep = 0 } = {}) {
    const tanIsDefined = Math.abs(Math.cos(angleRad)) > epsilon;
    const cotIsDefined = Math.abs(Math.sin(angleRad)) > epsilon;

    if (!tanIsDefined) {
        return {
            width: height / (inlineRep + 1),
            height: width / (blockRep + 1)
        }
    }
    if (!cotIsDefined) {
        return {
            width: width / (inlineRep + 1),
            height: height / (blockRep + 1)
        }
    }

    const helpline = (at) => ({
        x: (y) => (y - at.y) / Math.tan(angleRad) + at.x,
        y: (x) => Math.tan(angleRad) * (x - at.x) + at.y,
    });

    const l0 = helpline({ x: 0, y: 0 });
    const l1 = helpline({ x: width / (blockRep + 1), y: 0 });

    const s0 = { x: l0.x(0), y: 0 };
    const p0 = { x: l0.x(height), y: height };
    const s1 = { x: l1.x(0), y: 0 };
    const p1 = { x: l1.x(height), y: height };

    const line0 = { start: s0, end: p0 };
    const line1 = { start: s1, end: p1 };

    const width_I = lineLen(s0, p0) / (inlineRep + 1);
    const height_I = parLineDist(line0, line1);

    return { width: width_I, height: height_I }
}

export function getTranslate({ width = 500, height = 500, angleRad = 0, inlineRep = 0, blockRep = 0 } = {}) {
    const { width: width_I, height: height_I } = getInnerSize({
        width,
        height,
        angleRad,
        inlineRep,
        blockRep,
    })
    const scaleX = width_I / width
    const scaleY = height_I / height
    console.log({ width: width_I, height: height_I })
    return { x: scaleX, y: scaleY }
}

getTranslate({ width: 700, })
getTranslate({ width: 700, angleRad: Math.PI / 2 })
getTranslate({ width: 700, angleRad: Math.PI / 4 })