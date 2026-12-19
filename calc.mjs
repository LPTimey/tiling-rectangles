
export const epsilon = 0.0001;

Math.cot = (angleRad) => Math.cos(angleRad) / Math.sin(angleRad);
Math.square = (x) => x * x;

export function getInnerSize({ width = 500, height = 500, angleRad = 0, inlineRep = 1, blockRep = 1 } = {}) {
    const tanIsDefined = Math.abs(Math.cos(angleRad)) > epsilon;
    const cotIsDefined = Math.abs(Math.sin(angleRad)) > epsilon;

    if (!tanIsDefined || !cotIsDefined) {
        return { width: width / (inlineRep + 1), height: height / (blockRep + 1) }
    }

    let helpline = {
        x: (y) => y / Math.tan(angleRad),
        y: (x) => Math.tan(angleRad) * x,
    };

    let innerWidth = width / (inlineRep + 1);
    let innerHeight = height / (blockRep + 1);
    return { width: innerWidth, height: innerHeight }
}

console.log(getInnerSize({}))
console.log(getInnerSize({ angleRad: Math.PI / 2 }))
console.log(getInnerSize({ angleRad: Math.PI / 4 }))