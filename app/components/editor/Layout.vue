<script setup lang="ts">
import { arrows } from "images";

const emit = defineEmits<{
    navigate: [number];
}>();

const arrow = arrows[randomInt(0, 3)];
</script>

<template>
    <div>
        <img :src="arrow" alt="Previous Item" @click="emit('navigate', -1)" @dragstart.prevent />
        <slot name="innerEditorContent" />
        <img
            style="transform: rotate(180deg)"
            :src="arrow"
            alt="Next Item"
            @click="emit('navigate', 1)"
            @dragstart.prevent
        />
    </div>
</template>

<style scoped>
img:hover {
    transform: scale(1.15);
    transition: transform 0.2s;
}

img {
    transition: transform 0.2s;
    width: 130px;
    height: 130px;
    cursor: pointer;
    max-width: calc(100vw / 5);
    max-height: calc(100vh / 5);
}

div {
    align-items: center;
    display: flex;
    flex-direction: row;
    gap: 30px;
}
</style>
