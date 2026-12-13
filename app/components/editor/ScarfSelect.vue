<script setup lang="ts">
const saves = useSaves();
const robeColor = ref("Red");
const scarfClass = computed(() => robeColor.value.toLowerCase());
const scarfValue = ref(0);
const levelValue = ref(1);
const scarfRule = ref(0);

const recommendation = computed(() => {
    let recs = [
        [7, 12, 18, 22, 28, 30, 30, 30, 12, 30], // +1 row; values by nathanj
        [7, 11, 17, 22, 28, 30, 30, 30, 11, 30], // +2 row; +6 for white scarf
    ][scarfRule.value]!;
    let lvl = clamp(levelValue.value, 0, recs.length - 1);
    let suggested = recs[lvl]! + (robeColor.value === "Red" ? 0 : 6);
    return clamp(suggested, 0, 30);
});

const updateScarf = (val: number) => {
    writeData(saves, "u8", offsets.scarfValue, val);
};

watch(
    saves.get,
    () => {
        robeColor.value = (readData(saves, "u8", offsets.robeValue) as number) > 3 ? "White" : "Red";
        levelValue.value = clamp((readData(saves, "u8", offsets.levelValue) as number) - 1, 0, 11);
        scarfValue.value = clamp(readData(saves, "u8", offsets.scarfValue) as number, 0, 30);
        scarfRule.value = (readData(saves, "u8", offsets.symbolAmount) as number) % 2;
    },
    { deep: true, immediate: true },
);
</script>

<template>
    <div class="container">
        <div>Scarf Length - {{ scarfValue }}</div>
        <div class="scarfContainer">
            <div :class="'scarf activeScarf ' + scarfClass" :style="{ width: (scarfValue / 30) * 100 + '%' }" />
            <div :class="'scarf inactiveScarf ' + scarfClass" />
            <input
                type="range"
                min="0"
                max="30"
                :value="scarfValue"
                class="cursorPointer"
                @input="updateScarf(parseInt(($event.target as HTMLInputElement).value))"
            />
        </div>
        <div class="recommendation">
            Recommended scarf length for {{ robeColor }} Robe in {{ levelNames[levelValue + 1] }} is
            {{ recommendation }}
        </div>
    </div>
</template>

<style scoped>
.container {
    align-items: center;
    display: flex;
    flex-direction: column;
    width: 100%;
}

.scarfContainer {
    margin-top: 70px;
    margin-bottom: 40px;
    height: 94px;
    max-width: 60%;
    position: relative;
    aspect-ratio: 1020/47;
}

.scarf {
    height: 100%;
    background-repeat: no-repeat;
    background-position: top left;
    background-size: cover;
    position: absolute;
    top: 0px;
    left: 0px;
}

.red {
    background-image: url(images/scarf/red.png);
}

.white {
    background-image: url(images/scarf/white.png);
}

.activeScarf {
    z-index: 2;
    width: 0%;
}

.inactiveScarf {
    z-index: 1;
    filter: grayscale();
    width: 100%;
}

input {
    z-index: 4;
    width: 100%;
    height: 100%;
    background-color: transparent;
    position: absolute;
    appearance: none;
    -moz-appearance: none;
    -webkit-appearance: none;
}

input::-moz-range-thumb {
    width: 6px;
    height: 120px;
    background-color: white;
}

input::-webkit-slider-thumb {
    width: 6px;
    height: 120px;
    background-color: white;
    appearance: none;
    -moz-appearance: none;
    -webkit-appearance: none;
}

.recommendation {
    display: flex;
    justify-content: center;
    font-size: var(--font-size--heading);
    padding: 65px 0;
    max-width: 70%;
    text-align: center;
}
</style>
