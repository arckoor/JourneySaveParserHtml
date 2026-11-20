<script setup lang="ts">
const theme = useTheme();
const navbarExpanded = useNavBarExpanded();
const navbarClicked = useNavBarClicked();
const showEditor = useShowEditor();
const navHeight = defineModel();

const navbarRoot = useTemplateRef("navbarRoot");
const scrollWrap = useTemplateRef("scrollWrap");
const scrollContainer = useTemplateRef("scrollContainer");

const itemsHeight = ref(0);
const showLeftFade = ref(false);
const showRightFade = ref(false);

let resizeObserver = null as ResizeObserver | null;
let isDragging = false;
let dragMoved = false;
let dragStartX = 0;
let dragStartScrollLeft = 0;

const paths = computed(() => {
    let paths = [
        { p: "/stats/", n: "Statistics" },
        { p: "/", n: "Parser" },
        { p: "/help/", n: "Help" },
        { p: "/options/", n: "Options" },
        { p: "/about/", n: "About" },
    ];

    if (showEditor.value) {
        paths = JSON.parse(JSON.stringify(paths));
        paths.splice(0, 0, { p: "/editor/", n: "Editor" });
    }
    return paths;
});

onMounted(() => {
    resizeObserver = new ResizeObserver(tick);
    resizeObserver.observe(navbarRoot.value!);
    resizeObserver.observe(scrollWrap.value!);
});

onBeforeUnmount(() => {
    resizeObserver?.disconnect();
    window.removeEventListener("pointermove", onWindowPointerMove);
    window.removeEventListener("pointerup", onWindowPointerUp);
    window.removeEventListener("pointercancel", onWindowPointerUp);
});

const onPointerDown = (e: PointerEvent) => {
    if (e.pointerType !== "mouse") {
        return;
    }
    isDragging = true;
    dragMoved = false;
    dragStartX = e.clientX;
    dragStartScrollLeft = scrollContainer.value?.scrollLeft!;
    // Track the drag via window-level listeners instead of
    // setPointerCapture: capture can get stuck in real-world usage
    // (e.g. the pointerup firing somewhere capture doesn't expect),
    // and while captured, hover/pointerover stops being delivered to
    // the individual links underneath, breaking their :hover state
    // for the rest of the session.
    window.addEventListener("pointermove", onWindowPointerMove);
    window.addEventListener("pointerup", onWindowPointerUp);
    window.addEventListener("pointercancel", onWindowPointerUp);
};
const onWindowPointerMove = (e: PointerEvent) => {
    if (!isDragging) {
        return;
    }
    const delta = e.clientX - dragStartX;
    if (!dragMoved && Math.abs(delta) > 4) {
        dragMoved = true;
    }
    if (dragMoved) {
        scrollContainer.value!.scrollLeft = dragStartScrollLeft - delta;
    }
};
const onWindowPointerUp = () => {
    isDragging = false;
    window.removeEventListener("pointermove", onWindowPointerMove);
    window.removeEventListener("pointerup", onWindowPointerUp);
    window.removeEventListener("pointercancel", onWindowPointerUp);
};
const onContainerClick = (e: MouseEvent) => {
    if (dragMoved) {
        e.preventDefault();
        e.stopPropagation();
        dragMoved = false;
    }
};

const tick = async () => {
    await nextTick();

    let container = scrollContainer.value;
    showLeftFade.value = container?.scrollLeft! > 2;
    showRightFade.value = container?.scrollLeft! < container?.scrollWidth! - container?.clientWidth! - 2;

    itemsHeight.value = scrollWrap.value?.offsetHeight!;
    navHeight.value = navbarRoot.value?.offsetHeight!;
};

watch(showEditor, tick, { immediate: true });
</script>

<template>
    <div class="navbar" ref="navbarRoot" :class="theme.isLight ? 'navbar-light' : 'navbar-dark'">
        <div class="itemsCollapse" :style="{ maxHeight: (navbarExpanded ? itemsHeight : 0) + 'px' }">
            <div class="scrollWrap" ref="scrollWrap">
                <div class="fade fade-left" :class="{ visible: showLeftFade }"></div>
                <div
                    ref="scrollContainer"
                    class="flex"
                    @pointerdown="onPointerDown"
                    @scroll="tick"
                    @click.capture="onContainerClick"
                >
                    <NavBarItem
                        v-for="path in paths"
                        :key="path.n"
                        :link="path.p"
                        :display-name="path.n"
                        @retract="navbarExpanded = false"
                    />
                </div>
                <div class="fade fade-right" :class="{ visible: showRightFade }"></div>
            </div>
        </div>
        <div class="center" :class="!navbarClicked ? 'bounce' : ''" @click="navbarClicked = true">
            <img
                :style="{
                    transform: navbarExpanded ? 'rotate(90deg)' : 'rotate(270deg)',
                    cursor: 'pointer',
                }"
                src="~images/arrows/arrow1.svg"
                alt="Expand Navigation Bar"
                @click="navbarExpanded = !navbarExpanded"
                @dragstart.prevent
            />
        </div>
    </div>
</template>

<style scoped>
img {
    transform: rotate(270deg);
    transition: transform 0.3s;
    width: 70px;
}

.center {
    display: flex;
    justify-content: center;
    align-items: center;
}

.navbar {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: var(--navbar-height);
    z-index: 9999;
}

.itemsCollapse {
    overflow: hidden;
    max-height: 0px;
    transition: max-height var(--navbar-time);
}

.scrollWrap {
    position: relative;
    padding: 10px;
}

.flex {
    display: flex;
    flex-wrap: nowrap;
    justify-content: space-evenly;
    text-align: center;
    overflow-x: auto;
    scrollbar-width: none;
    -ms-overflow-style: none;
    -webkit-overflow-scrolling: touch;
    touch-action: pan-x;
    cursor: grab;
}

.flex::-webkit-scrollbar {
    display: none;
}

.flex:active {
    cursor: grabbing;
}

.fade {
    position: absolute;
    top: 0;
    bottom: 0;
    width: 24px;
    pointer-events: none;
    z-index: 1;
    background: #ffffff60;
    backdrop-filter: blur(6px);
    -webkit-backdrop-filter: blur(6px);
    border-radius: 0;
    opacity: 0;
    transition: opacity 0.25s ease;
}

.fade.visible {
    opacity: 1;
}

.fade-left {
    left: 0;
    mask-image: linear-gradient(to right, black, transparent);
    -webkit-mask-image: linear-gradient(to right, black, transparent);
}

.fade-right {
    right: 0;
    mask-image: linear-gradient(to left, black, transparent);
    -webkit-mask-image: linear-gradient(to left, black, transparent);
}

.bounce {
    animation: 5s infinite arrowBounce;
}

@keyframes arrowBounce {
    5% {
        transform: translateY(0px);
    }

    10% {
        transform: translateY(20px);
    }

    15% {
        transform: translateY(0px);
    }

    25% {
        transform: translateY(0px);
    }

    30% {
        transform: translateY(20px);
    }

    35% {
        transform: translateY(0px);
    }

    100% {
        transform: translateY(0px);
    }
}
</style>
