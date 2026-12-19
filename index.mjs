
import { getInnerSize } from "./calc.mjs";
const preview = document.querySelector("#preview");
const form = document.querySelector("form");
const exportButton = document.querySelector("#export");

let currentSvgUrl = null;

function readFileAsDataUrl(file) {
    return new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.onload = () => resolve(reader.result);
        reader.onerror = () => reject(reader.error);
        reader.readAsDataURL(file);
    });
}

function escapeXml(value) {
    return String(value)
        .replaceAll("&", "&amp;")
        .replaceAll('"', "&quot;")
        .replaceAll("<", "&lt;")
        .replaceAll(">", "&gt;");
}

async function makeSvg() {
    const width = Number(form.elements.w.value);
    const height = Number(form.elements.h.value);
    const inlineRepetitions = Number(form.elements.i.value);
    const blockRepetitions = Number(form.elements.b.value);
    const angleDeg = Number(form.elements.a.value);
    const angleRad = angleDeg * (Math.PI / 180)

    if (
        !Number.isInteger(width) || width < 1 ||
        !Number.isInteger(height) || height < 1 ||
        !Number.isInteger(inlineRepetitions) || inlineRepetitions < 0 ||
        !Number.isInteger(blockRepetitions) || blockRepetitions < 0 ||
        !Number.isFinite(angleDeg)
    ) {
        throw new Error("Enter valid dimensions, repetition counts, and angle.");
    }

    const file = form.elements.t.files[0];

    // Use the selected file, or load the default image beside this script.
    const imageDataUrl = file
        ? await readFileAsDataUrl(file)
        : await fetch("UVTest.png")
            .then((response) => {
                if (!response.ok) throw new Error("Could not load UVTest.png.");
                return response.blob();
            })
            .then((blob) => readFileAsDataUrl(blob));

    const { width:tileWidth, height:tileHeight } = getInnerSize({ width, height, angleRad, blockRep: blockRepetitions, inlineRep: inlineRepetitions })

    const svg = `
<svg xmlns="http://www.w3.org/2000/svg"
     width="${width}" height="${height}"
     viewBox="0 0 ${width} ${height}">
  <defs>
    <pattern id="tile"
             width="${tileWidth}" height="${tileHeight}"
             patternUnits="userSpaceOnUse"
             patternTransform="rotate(${angleDeg} 0 0)">
      <image href="${escapeXml(imageDataUrl)}"
             width="${tileWidth}" height="${tileHeight}"
             preserveAspectRatio="none"/>
    </pattern>
  </defs>
  <rect width="${width}" height="${height}" fill="url(#tile)"/>
</svg>`.trim();

    return svg;
}

async function render() {
    try {
        const svg = await makeSvg();

        if (currentSvgUrl) {
            URL.revokeObjectURL(currentSvgUrl);
        }

        currentSvgUrl = URL.createObjectURL(
            new Blob([svg], { type: "image/svg+xml;charset=utf-8" })
        );
        preview.src = currentSvgUrl;
        preview.style.width = "100%";
        preview.style.height = "auto";
    } catch (error) {
        console.error("Could not create preview:", error);
    }
}

form.addEventListener("input", render);
form.elements.t.addEventListener("change", render);

exportButton.addEventListener("click", async () => {
    try {
        const svg = await makeSvg();
        const url = URL.createObjectURL(
            new Blob([svg], { type: "image/svg+xml;charset=utf-8" })
        );

        const link = document.createElement("a");
        link.href = url;
        link.download = "tiling-rectangle.svg";
        link.click();

        setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch (error) {
        console.error("Could not export SVG:", error);
    }
});

render();
