<script setup lang="ts">
import { Curtains } from "vue-curtains";

const curtainsAvailable = useCurtainsAvailable();
const curtain = ref(Curtains);
const drawing = ref(false);
const curtainsParams = {
    production: !(process.env.NODE_ENV === "development"),
    watchScroll: false,
    premultipliedAlpha: true,
    failIfMajorPerformanceCaveat: true,
};

const bufferCurtain = (curt: typeof Curtains) => {
    if (curtainsAvailable.value) {
        curtain.value = curt;
        curtain.value.disableDrawing();
    }
};
const onContextLost = (curt: typeof Curtains) => {
    if (curtainsAvailable.value) {
        curt.restoreContext();
    }
};
const onError = () => (curtainsAvailable.value = false);
const callback = () => {
    drawing.value = !drawing.value;
    if (curtainsAvailable.value) {
        if (drawing.value) {
            curtain.value.enableDrawing();
        } else {
            curtain.value.disableDrawing();
        }
    }
};
</script>

<template>
    <Curtains
        class="canvasWrapper"
        :params="curtainsParams"
        @context-lost="onContextLost"
        @error="onError"
        @success="bufferCurtain"
    >
        <slot name="content" :render-callback="callback" />
    </Curtains>
</template>

<style>
.canvasWrapper {
    position: fixed;
    top: 20vh;
    left: 30%;
    width: 40%;
    height: 60vh;
    pointer-events: none;
}
</style>
