<script setup lang="ts">
import { levels } from "~/assets/images";
const saves = useSaves();
const levelIndex = ref(1);

const changeLevel = (mode: number) => {
    const levelData = wrap(1, 11, levelIndex.value + mode);
    writeData(saves, "u8", offsets.levelValue, levelData);
};

watch(saves.get, () => (levelIndex.value = readData(saves, "u8", offsets.levelValue) as number), {
    deep: true,
    immediate: true,
});
</script>

<template>
    <div>{{ levelIndex + " - " + levelNames[levelIndex] }}</div>
    <EditorLayout @navigate="changeLevel">
        <template #innerEditorContent>
            <img :src="levels[levelIndex - 1]" :alt="`Level ${levelNames[levelIndex]}`" @dragstart.prevent />
        </template>
    </EditorLayout>
</template>

<style scoped>
div {
    display: flex;
    justify-content: center;
    margin-bottom: 40px;
}

img {
    width: 40%;
    min-width: 400px;
    border: 4px dashed #ffffff;
}
</style>
