<script setup lang="ts">
import { robe } from "images";
const saves = useSaves();
const theme = useTheme();
const curtainsAvailable = useCurtainsAvailable();

const robeData = ref(0);
const color = ref(0);
const tier = ref(0);

const updateRobe = (mode: number) => {
    if (mode !== 0) {
        let newRobeData = robeData.value + mode;
        robeData.value = robeData.value > 3 ? wrap(4, 6, newRobeData) : wrap(0, 3, newRobeData);
    } else {
        robeData.value = robeData.value ? (robeData.value > 3 ? robeData.value - 3 : robeData.value + 3) : 4;
    }
    writeData(saves, "u8", offsets.robeValue, robeData.value);
};

watch(
    saves.get,
    () => {
        robeData.value = readData(saves, "u8", offsets.robeValue) as number;
        color.value = robeData.value > 3 ? 1 : 0;
        tier.value = robeData.value > 3 ? robeData.value - 4 : robeData.value;
    },
    { deep: true, immediate: true },
);
</script>

<template>
    <EditorLayout @navigate="updateRobe">
        <template #innerEditorContent>
            <CurtainsRobeClothAnim v-if="curtainsAvailable" :robe-data="robeData" />
            <img v-else :src="robe[color]![tier]" alt="The currently selected Robe" @dragstart.prevent />
        </template>
    </EditorLayout>
    <div class="button-container">
        <div :class="theme.background + ' cursorPointer button'" @click="updateRobe(0)">Toggle Color</div>
    </div>
</template>

<style scoped>
div {
    margin-top: 30px;
    display: flex;
    justify-content: center;
    margin-bottom: 10px;
}

img {
    width: 270px;
    height: 540px;
}

.button-container {
    display: flex;
    justify-content: center;
    align-items: center;
}

.button {
    padding: 5px 10px;
}
</style>
