import * as THREE from "three";
import { UVsDebug } from "three/addons/utils/UVsDebug.js";
import { GLTFExporter } from "three/addons/exporters/GLTFExporter.js";
import { getTranslate } from "./calc.mjs";

/** @type {HTMLCanvasElement} */
const preview = document.querySelector("canvas");
const form = document.querySelector("form");

function main() {
    const renderer = new THREE.WebGLRenderer({
        canvas: preview,
        alpha: true,
        preserveDrawingBuffer: true
    });

    const scene = new THREE.Scene();
    const camera = new THREE.OrthographicCamera(
        -0.5, 0.5, 0.5, -0.5, 0.1, 100
    );
    camera.position.z = 10;

    const pivot = new THREE.Group();
    scene.add(pivot);

    const material = new THREE.MeshBasicMaterial({
        color: 0xffffff,
        side: THREE.DoubleSide
    });

    const mesh = new THREE.Mesh(
        new THREE.PlaneGeometry(1, 1),
        material
    );
    pivot.add(mesh);

    const textureLoader = new THREE.TextureLoader();
    let loadedTextureSource = null;
    let currentTexture = null;

    async function render() {
        const width = Number(form.elements.w.value);
        const height = Number(form.elements.h.value);
        const inlineRepetitions = Number(form.elements.i.value);
        const blockRepetitions = Number(form.elements.b.value);
        const angle = Number(form.elements.a.value);
        const angleRad = THREE.MathUtils.degToRad(angle);
        const scale = getTranslate({ width, height, angleRad, inlineRep: inlineRepetitions, blockRep: blockRepetitions })

        if (
            !Number.isInteger(width) || width < 1 ||
            !Number.isInteger(height) || height < 1 ||
            !Number.isInteger(inlineRepetitions) || inlineRepetitions < 0 ||
            !Number.isInteger(blockRepetitions) || blockRepetitions < 0 ||
            !Number.isFinite(angle)
        ) {
            console.warn("Skip render: invalid input.");
            return;
        }

        const file = form.elements.t.files[0];
        const textureSource = file ? URL.createObjectURL(file) : "UVTest.png";

        try {
            if (textureSource !== loadedTextureSource) {
                const nextTexture = await textureLoader.loadAsync(textureSource);

                nextTexture.wrapS = THREE.RepeatWrapping;
                nextTexture.wrapT = THREE.RepeatWrapping;
                nextTexture.colorSpace = THREE.SRGBColorSpace;

                if (currentTexture) {
                    currentTexture.dispose();

                    // Revoke the previous file URL, if one was used.
                    if (loadedTextureSource?.startsWith("blob:")) {
                        URL.revokeObjectURL(loadedTextureSource);
                    }
                }

                currentTexture = nextTexture;
                loadedTextureSource = textureSource;
                material.map = currentTexture;
                material.needsUpdate = true;
            } else if (file) {
                // This URL was created for this render but the texture was already loaded.
                URL.revokeObjectURL(textureSource);
            }
        } catch (error) {
            if (textureSource.startsWith("blob:")) {
                URL.revokeObjectURL(textureSource);
            }
            console.error("Could not load texture:", error);
            return;
        }

        currentTexture.needsUpdate = true;

        // Put the pivot at the rectangle's top-left corner.
        // The centered plane is offset so it rotates around that pivot.
        mesh.geometry.dispose();
        mesh.geometry = new THREE.PlaneGeometry(width, height);
        function inverseTransformUVs(mesh, scale, angleRad, width, height) {
            const uv = mesh.geometry.getAttribute("uv");
            if (!uv) return;

            const cos = Math.cos(angleRad);
            const sin = Math.sin(angleRad);

            for (let i = 0; i < uv.count; i++) {
                const U = uv.getX(i);
                const V = uv.getY(i) - 1; // offset from the UV pivot

                // Convert normalized UV offsets to global rectangle units.
                const x = U * width;
                const y = V * height;

                // Inverse-rotate in global space, undo scale, then normalize.
                uv.setXY(
                    i,
                    (cos * x + sin * y) / scale.x / width,
                    (-sin * x + cos * y) / scale.y / height + 1
                );
            }

            uv.needsUpdate = true;
        }


        inverseTransformUVs(mesh, scale, angleRad, width, height)
        mesh.position.set(width / 2, -height / 2, 0);
        pivot.position.set(-width / 2, height / 2, 0);
        // pivot.rotation.z = THREE.MathUtils.degToRad(angle);

        camera.left = -width / 2;
        camera.right = width / 2;
        camera.top = height / 2;
        camera.bottom = -height / 2;
        camera.updateProjectionMatrix();

        renderer.setSize(width, height, false);
        renderer.render(scene, camera);

        const uvCanvas = UVsDebug(mesh.geometry, 1000);
        uvCanvas.style.border = "1px solid black"
        document.body.appendChild(uvCanvas);
    }

    form.addEventListener("input", render);
    form.elements.t.addEventListener("change", render);

    form.addEventListener("submit", (event) => {
        event.preventDefault();

        renderer.domElement.toBlob((blob) => {
            if (!blob) {
                console.error("Could not export preview as PNG.");
                return;
            }

            const url = URL.createObjectURL(blob);
            const link = document.createElement("a");

            link.href = url;
            link.target = "_blank";
            link.download = "tiling-strip.png";
            link.click();

            setTimeout(() => URL.revokeObjectURL(url), 0);
        }, "image/png");
    });
    document.getElementById("export").addEventListener("click", async () => {
        try {
            const exporter = new GLTFExporter();
            const result = await exporter.parseAsync(pivot, { binary: true });

            const url = URL.createObjectURL(
                new Blob([result], { type: "model/gltf-binary" })
            );

            const link = document.createElement("a");
            link.href = url;
            link.download = "tiling-rectangle.glb";
            link.click();

            setTimeout(() => URL.revokeObjectURL(url), 1000);
        } catch (error) {
            console.error("Could not export GLB:", error);
        }
    });


    render();
}

main();
