<script lang="ts">
	import { onDestroy, onMount } from "svelte";
	import PhotoSwipeLightbox from "photoswipe/lightbox";
	import "photoswipe/style.css";

	export let items: { src: string; title?: string; description?: string }[] = [];

	let lightbox: PhotoSwipeLightbox | undefined;

	onMount(() => {
		lightbox = new PhotoSwipeLightbox({
			gallery: "#gallery-grid img",
			pswpModule: () => import("photoswipe"),
			padding: { top: 20, bottom: 20, left: 20, right: 20 },
			wheelToZoom: true,
			arrowPrev: false,
			arrowNext: false,
			imageClickAction: "close",
			tapAction: "close",
			doubleTapAction: "zoom",
		});
		lightbox.addFilter("domItemData", (itemData, element) => {
			if (element instanceof HTMLImageElement) {
				itemData.src = element.currentSrc || element.src;
				itemData.w = Number(element.naturalWidth || itemData.w);
				itemData.h = Number(element.naturalHeight || itemData.h);
				itemData.msrc = element.src;
			}
			return itemData;
		});
		lightbox.init();
	});

	onDestroy(() => {
		lightbox?.destroy();
	});
</script>

{#if items.length === 0}
	<p class="empty">相册还是空的，去 <code>src/data/gallery.json</code> 里添加图片吧。</p>
{:else}
	<div id="gallery-grid" class="grid">
		{#each items as item}
			<figure class="item">
				<div class="thumb">
					<img src={item.src} alt={item.title || item.description || ""} loading="lazy" />
				</div>
				{#if item.title || item.description}
					<figcaption>
						{#if item.title}<span class="title">{item.title}</span>{/if}
						{#if item.description}<span class="desc">{item.description}</span>{/if}
					</figcaption>
				{/if}
			</figure>
		{/each}
	</div>
{/if}

<style>
	.grid {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 0.75rem;
	}

	@media (min-width: 768px) {
		.grid {
			grid-template-columns: repeat(3, minmax(0, 1fr));
			gap: 1rem;
		}
	}

	.item {
		margin: 0;
		border-radius: 0.75rem;
		overflow: hidden;
		background: var(--btn-regular-bg);
	}

	.thumb {
		aspect-ratio: 1 / 1;
		overflow: hidden;
	}

	.thumb img {
		display: block;
		width: 100%;
		height: 100%;
		object-fit: cover;
		transition: transform 0.35s ease;
	}

	.item:hover .thumb img {
		transform: scale(1.05);
	}

	figcaption {
		padding: 0.5rem 0.65rem;
		display: flex;
		flex-direction: column;
		gap: 0.15rem;
	}

	.title {
		font-size: 0.85rem;
		font-weight: 500;
		color: rgb(0 0 0 / 0.7);
	}

	:global(.dark) .title {
		color: rgb(255 255 255 / 0.75);
	}

	.desc {
		font-size: 0.75rem;
		color: rgb(0 0 0 / 0.45);
	}

	:global(.dark) .desc {
		color: rgb(255 255 255 / 0.45);
	}

	.empty {
		font-size: 0.9rem;
		color: rgb(0 0 0 / 0.5);
	}

	:global(.dark) .empty {
		color: rgb(255 255 255 / 0.5);
	}
</style>
