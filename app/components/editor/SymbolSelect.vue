<script setup lang="ts">
const emit = defineEmits<{
    returnToOverview: [];
}>();

const theme = useTheme();
const saves = useSaves();

const symbolIndex = ref(0);
const symbolRef = useTemplateRef("symbol");
let superseded = false;

const changeSymbol = (mode: number) => {
    let symbolData = readData(saves, "u8", offsets.symbolValue) as number;
    symbolData += mode;
    symbolData = wrap(0, 20, symbolData);
    writeData(saves, "u8", offsets.symbolValue, symbolData);
};

const randomSymbol = () => {
    superseded = true;
    const symbolData = readData(saves, "u8", offsets.symbolValue) as number;
    let randomData = symbolData;
    do {
        randomData = randomInt(0, 20);
    } while (symbolData === randomData);
    writeData(saves, "u8", offsets.symbolValue, randomData);
    symbolRef.value?.classList.add("fade");
    setTimeout(() => emit("returnToOverview"), 300);
};
watch(
    saves.get,
    () => {
        if (!superseded) symbolIndex.value = readData(saves, "u8", offsets.symbolValue) as number;
    },
    { deep: true, immediate: true },
);
</script>

<template>
    <div>Symbol {{ symbolIndex }}</div>
    <EditorLayout @navigate="changeSymbol">
        <template #innerEditorContent>
            <div ref="symbol" class="glyphDisplay bigGlyph">
                {{ String.fromCharCode(0xf101 + symbolIndex) }}
            </div>
        </template>
    </EditorLayout>
    <div class="button-container">
        <div :class="theme.background + ' cursorPointer button'" @click="randomSymbol">Random Symbol</div>
    </div>
</template>

<style scoped>
@keyframes fade-out {
    0% {
        opacity: 1;
    }

    100% {
        opacity: 0;
    }
}

div {
    display: flex;
    justify-content: center;
    margin-bottom: 30px;
}

.bigGlyph {
    font-size: min(230px, min(45vw, 45vh));
}

.fade {
    animation: fade-out 0.3s;
    opacity: 0;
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
