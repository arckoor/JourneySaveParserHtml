<script setup lang="ts">
const saves = useSaves();
const theme = useTheme();
const displayDropZone = useDisplayDropZone();
const editorConsent = useEditorConsent();

const active = ref([0, 0, 0, 0, 0]);

const returnToOverview = () => active.value.forEach((_, i, a) => (a[i] = 0));
const download = () => {
    // https://stackoverflow.com/a/30832210
    const save = saves.get();
    let file = new Blob([save.u8]);
    let a = document.createElement("a"),
        url = URL.createObjectURL(file);
    a.href = url;
    a.download = "SAVE.BIN";
    document.body.appendChild(a);
    a.click();
    setTimeout(() => {
        document.body.removeChild(a);
        window.URL.revokeObjectURL(url);
    }, 0);
};

watch(
    saves.get,
    () => {
        const levelData = readData(saves, "u8", offsets.levelValue);
        if (levelData === 0) {
            writeData(saves, "u8", offsets.levelValue, 1);
        }
    },
    { deep: true, immediate: true },
);
</script>

<template>
    <div v-if="!editorConsent && !displayDropZone" class="consentZone">
        The editor should be used with caution.<br />
        Use common sense to not ruin the experience for other players. <br />
        Please acknowledge these responsibilities before proceeding.
        <div class="consentButton cursorPointer" @click="editorConsent = true">I understand.</div>
    </div>
    <CurtainsCurtainWrapper v-if="editorConsent && !displayDropZone">
        <template #content="{ renderCallback }">
            <div class="editZone">
                <EditorOverview
                    :enable="(idx: number) => (active[idx] = 1)"
                    :callback="renderCallback"
                    v-if="active.every((e: number) => e === 0)"
                />
                <EditorLevelSelect v-if="active[0] === 1" />
                <EditorRobeSelect v-if="active[1] === 1" />
                <EditorScarfSelect v-if="active[2] === 1" />
                <EditorSymbolSelect v-if="active[3] === 1" @return-to-overview="returnToOverview" />
                <EditorCompanions v-if="active[4] === 1" />
                <div class="flex-container">
                    <div
                        v-if="active.some((e: number) => e > 0)"
                        :class="theme.background + ' flex-item cursorPointer'"
                        @click="
                            if (active[1]) {
                                renderCallback();
                            }
                            returnToOverview();
                        "
                    >
                        Back
                    </div>
                    <div :class="theme.background + ' flex-item cursorPointer'" @click="download">Download</div>
                </div>
            </div>
        </template>
    </CurtainsCurtainWrapper>
</template>

<style scoped>
.consentZone {
    font-size: var(--font-size--section);
    text-align: center;
    display: flex;
    justify-content: center;
    align-items: center;
    flex-direction: column;
    min-height: 100vh;
    margin: 0 50px;
}

.consentButton {
    margin-top: 60px;
    padding: 10px 20px 10px 20px;
    border: 4px dashed #ffffff;
    width: fit-content;
    display: flex;
}

.editZone {
    display: flex;
    justify-content: center;
    align-items: center;
    flex-direction: column;
    width: 100%;
    height: 100%;
    font-size: var(--font-size--heading);
    margin: 0;
}

.editZone > div:first-of-type {
    margin-top: 100px;
}

.flex-container {
    display: flex;
    justify-content: space-evenly;
    align-items: center;
    width: 60%;
    @media (max-width: 1160px) {
        width: unset;
    }
}

.flex-item {
    flex-basis: 350px;
    width: fit-content;
    text-align: center;
    padding: 5px 10px;
}
</style>
