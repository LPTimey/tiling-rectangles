
import { getInnerSize } from "./calc.mjs";
const preview = document.querySelector("#preview");
const form = document.querySelector("form");
const output = document.querySelector("output");

let currentSvgUrl = null; 
let renderTimer;
const renderDelay = 1000; // ms

function scheduleRender() {
    clearTimeout(renderTimer);
    renderTimer = setTimeout(render, renderDelay);
}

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

    const { width: tileWidth, height: tileHeight } = getInnerSize({ width, height, angleRad, blockRep: blockRepetitions, inlineRep: inlineRepetitions })
    output.innerText = `Inner Image AspectRatio: ${tileWidth/tileHeight}`;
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

function download(blob, filename) {
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");

    link.href = url;
    link.download = filename;
    link.click();

    setTimeout(() => URL.revokeObjectURL(url), 1000);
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

form.addEventListener("input", scheduleRender);
form.elements.t.addEventListener("change", scheduleRender);

form.addEventListener("submit", async (e) => {
    e.preventDefault();

    try {
        const svg = await makeSvg();
        const format = e.submitter?.name;

        if (format === "svg") {
            download(
                new Blob([svg], { type: "image/svg+xml;charset=utf-8" }),
                "tiling-rectangle.svg"
            );
            return;
        }

        if (format === "png") {
            const width = Number(form.elements.w.value);
            const height = Number(form.elements.h.value);

            const svgUrl = URL.createObjectURL(
                new Blob([svg], { type: "image/svg+xml;charset=utf-8" })
            );

            try {
                const image = new Image();
                image.src = svgUrl;
                await image.decode();

                const canvas = document.createElement("canvas");
                canvas.width = width;
                canvas.height = height;
                canvas.getContext("2d").drawImage(image, 0, 0, width, height);

                const pngBlob = await new Promise((resolve, reject) => {
                    canvas.toBlob((blob) => {
                        if (blob) resolve(blob);
                        else reject(new Error("Could not create PNG."));
                    }, "image/png");
                });

                download(pngBlob, "tiling-rectangle.png");
            } finally {
                URL.revokeObjectURL(svgUrl);
            }
        }
    } catch (error) {
        console.error("Could not export image:", error);
    }
});

render();
