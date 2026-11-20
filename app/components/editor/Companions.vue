<script setup lang="ts">
import { arrows } from "~/assets/images";

interface Companion {
    name: string;
    id: string;
}

const saves = useSaves();
const theme = useTheme();

const arrow = arrows[randomInt(0, 3)];
const companions = ref([] as Array<Companion>);
const companionNumber = ref(0);

const swap = (a: number, b: number) => {
    if (b < 0) {
        b = 7;
    } else if (b >= 8) {
        b = 0;
    }

    const swapArray = (base: number, size: number) => {
        const aData = readData(saves, "u8", base + size * a, size) as Uint8Array<ArrayBuffer>;
        const bData = readData(saves, "u8", base + size * b, size) as Uint8Array<ArrayBuffer>;

        writeDataArray(saves, base + size * a, bData);
        writeDataArray(saves, base + size * b, aData);
    };

    swapArray(offsets.companionName, offsets.companionOffset);
    swapArray(0x11c8, offsets.companionSymbolOffset);
};

const clear = (idx: number) => {
    writeData(saves, "u8", offsets.companionName + offsets.companionOffset * idx, 0, offsets.companionOffset);
    writeData(saves, "u8", 0x11c8 + offsets.companionSymbolOffset * idx, 0, offsets.companionSymbolOffset);
};

const clearAll = () => {
    writeData(saves, "u8", offsets.companionName, 0, offsets.companionOffset * 8);
    writeData(saves, "u8", 0x11c8, 0, offsets.companionSymbolOffset * 8);
    writeData(saves, "u8", offsets.companionAmount, 0);
};

const checkInput = (event: KeyboardEvent) => {
    if (!/[\d]/.test(event.key) && !["Backspace", "Delete", "ArrowLeft", "ArrowRight", "Tab"].includes(event.key)) {
        event.preventDefault();
    }
};

const updateCompanionNumber = () => {
    if ((companionNumber as unknown as string) === "") {
        return;
    }
    companionNumber.value = clamp(companionNumber.value, 0, 8);
    writeData(saves, "u8", offsets.companionAmount, companionNumber.value);
};

watch(
    saves.get,
    () => {
        let newCompanions = [];
        for (let i = 0; i < 8; i++) {
            const tempNameBuffer = readData(
                saves,
                "u8",
                offsets.companionName + offsets.companionOffset * i,
                24,
            ) as Uint8Array;
            const nameBuffer = tempNameBuffer.subarray(0, tempNameBuffer.indexOf(0x00));
            const name = new TextDecoder().decode(nameBuffer);
            const id = readData(saves, "u32", offsets.companionID + offsets.companionOffset * i) as number;
            newCompanions.push({ name: name === "" ? "<none>" : name, id: id === 0 ? "<none>" : id.toString() });
        }
        companions.value = newCompanions;
        companionNumber.value = readData(saves, "u8", offsets.companionAmount) as number;
    },
    { deep: true, immediate: true },
);
</script>

<template>
    <div class="companions">
        <div></div>
        <div>Name</div>
        <div>ID</div>
        <template v-for="(companion, idx) in companions" :key="idx">
            <div class="inner companion-buttons">
                <img class="up" :src="arrow" alt="Up" @dragstart.prevent @click="swap(idx, idx - 1)" />
                <span @click="clear(idx)">x</span>
                <img class="down" :src="arrow" alt="Down" @dragstart.prevent @click="swap(idx, idx + 1)" />
            </div>
            <div class="inner">{{ companion.name }}</div>
            <div class="inner">{{ companion.id }}</div>
        </template>
    </div>
    <div class="button-container">
        <div>
            Set Companion Number:<input
                v-model.number="companionNumber"
                @input="updateCompanionNumber"
                @keydown="checkInput"
                type="number"
                placeholder=""
                class="number-input"
            />
        </div>
        <div :class="theme.background + ' cursorPointer button'" @click="clearAll">Clear all</div>
    </div>
</template>

<style scoped>
.button-container {
    display: flex;
    justify-content: center;
    align-items: center;
    flex-direction: column;
}

.button {
    padding: 5px 10px;
}

.companions {
    display: grid;
    grid-template-columns: auto auto auto;
    gap: 8px 100px;
    align-items: center;
    margin-bottom: 30px;
}

.companion-buttons {
    display: flex;
    justify-content: center;
    flex-direction: row;
}

.companion-buttons > * {
    cursor: pointer;
    margin: 0 10px;
    cursor: pointer;
    transition: transform 0.2s;
}

.companion-buttons > span:hover {
    transform: scale(1.15);
}

.up {
    transform: rotate(90deg);
}

.up:hover {
    transform: rotate(90deg) scale(1.15);
}

.down {
    transform: rotate(270deg);
}

.down:hover {
    transform: rotate(270deg) scale(1.15);
}

.inner {
    font-size: var(--font-size--default);
}

.companions > div {
    text-align: center;
}

.number-input {
    background: transparent;
    border: none;
    outline: none;
    text-align: center;
    width: 40px;
    font-family: "Eyeglass Condensed Bold", sans-serif;
    margin-left: 10px;
    border-bottom: 1px solid currentColor;

    font-size: var(--font-size--default);
    color: inherit;
}

.number-input::-webkit-outer-spin-button,
.number-input::-webkit-inner-spin-button {
    -webkit-appearance: none;
    margin: 0;
}

.number-input[type="number"] {
    appearance: textfield;
    -moz-appearance: textfield;
}
</style>
