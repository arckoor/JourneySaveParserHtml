<script setup lang="ts">
import { robe } from "images";
import { Plane } from "vue-curtains";
import { Texture } from "curtainsjs";
import vertexShader from "assets/shaders/vertex.glsl?raw";
import fragmentShader from "assets/shaders/fragment.glsl?raw";

const props = defineProps<{
    robeData: number;
}>();

const curtainsAvailable = useCurtainsAvailable();
const planeProps = {
    vertexShader: vertexShader,
    fragmentShader: fragmentShader,
    visible: false,
    widthSegments: 20,
    heightSegments: 40,
    uniforms: {
        time: {
            name: "uTime",
            type: "1f",
            value: 0,
        },
        seed: {
            name: "uSeed",
            type: "1f",
            value: randomFloat(5000, 40000),
        },
    },
};
const activeTexture = ref(Texture);
const currentTextureIndex = ref(props.robeData);
const ready = ref(false);

const onRender = (plane: typeof Plane) => {
    textureSwap(plane);
    plane.uniforms.time.value++;
};
const onReady = (plane: typeof Plane) => {
    activeTexture.value = plane.createTexture({
        sampler: "uTexture",
        fromTexture: plane.textures[currentTextureIndex.value],
    });
    ready.value = true;
    plane.visible = true;
};
const onError = () => (curtainsAvailable.value = false);
const textureSwap = (plane: typeof Plane) => {
    if (props.robeData !== currentTextureIndex.value && ready.value) {
        currentTextureIndex.value = props.robeData;
        activeTexture.value.setSource(plane.images[currentTextureIndex.value]);
    }
};
</script>

<template>
    <Plane class="plane" :params="planeProps" @render="onRender" @ready="onReady" @error="onError">
        <template v-for="i in 2">
            <template v-for="j in 4">
                <img :src="robe[i - 1]![j - 1]" v-if="i === 2 ? j < 4 : true" :key="4 * (i - 1) + (j - 1)" />
            </template>
        </template>
    </Plane>
</template>

<style scoped>
.plane {
    width: 20vh;
    height: 40vh;
}

img {
    display: none;
}
</style>
