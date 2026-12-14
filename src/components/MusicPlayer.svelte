<script lang="ts">
	import songs from "../data/songs.json";

	type Song = { title: string; artist?: string; url: string };
	const list: Song[] = songs as Song[];

	let audio: HTMLAudioElement | undefined;
	let order: number[] = [];
	let orderPos = -1;
	let current: Song | null = null;
	let playing = false;
	let duration = 0;
	let currentTime = 0;
	let lastPlayed = -1;
	let errorMsg = "";

	function shuffle<T>(arr: T[]): T[] {
		const a = [...arr];
		for (let i = a.length - 1; i > 0; i--) {
			const j = Math.floor(Math.random() * (i + 1));
			[a[i], a[j]] = [a[j], a[i]];
		}
		return a;
	}

	// 洗牌一轮：一轮内不重复；新一轮的第一首避开上一轮最后一首
	function startRound(): number {
		order = shuffle(list.map((_, i) => i));
		if (list.length > 1 && order[0] === lastPlayed) {
			[order[0], order[1]] = [order[1], order[0]];
		}
		orderPos = 0;
		return order[0];
	}

	async function playIndex(index: number) {
		const song = list[index];
		if (!song || !audio) return;
		current = song;
		lastPlayed = index;
		errorMsg = "";
		audio.src = song.url;
		duration = 0;
		currentTime = 0;
		try {
			await audio.play();
			playing = true;
		} catch {
			playing = false;
			errorMsg = "播放失败";
		}
	}

	function next() {
		if (list.length === 0) return;
		if (orderPos + 1 >= order.length) {
			void playIndex(startRound());
		} else {
			orderPos += 1;
			void playIndex(order[orderPos]);
		}
	}

	async function toggle() {
		if (!current) {
			void playIndex(startRound());
			return;
		}
		if (!audio) return;
		if (audio.paused) {
			try {
				await audio.play();
				playing = true;
			} catch {
				playing = false;
				errorMsg = "播放失败";
			}
		} else {
			// “停止” = 暂停，不重置进度，面板保持显示
			audio.pause();
			playing = false;
		}
	}

	function onTimeUpdate() {
		if (audio) currentTime = audio.currentTime || 0;
	}

	function onLoaded() {
		if (audio) duration = audio.duration || 0;
	}

	function onEnded() {
		playing = false;
		next();
	}

	function onError() {
		playing = false;
		errorMsg = "音频加载失败";
	}

	function seek(event: Event) {
		if (!audio) return;
		const target = event.currentTarget as HTMLInputElement;
		const val = Number(target.value);
		if (duration > 0) audio.currentTime = (val / 1000) * duration;
	}

	function fmt(sec: number): string {
		if (!Number.isFinite(sec)) return "0:00";
		const s = Math.floor(sec % 60);
		const m = Math.floor(sec / 60);
		return `${m}:${String(s).padStart(2, "0")}`;
	}

	$: progress = duration > 0 ? (currentTime / duration) * 1000 : 0;
</script>

{#if list.length > 0}
	<div class="music-player" aria-label="音乐播放器">
		<div class="top">
			<span class="title">{current ? current.title : "点歌"}</span>
			{#if current?.artist}<span class="artist">{current.artist}</span>{/if}
		</div>
		<div class="row">
			<button class="ctrl" on:click={toggle} aria-label={playing ? "暂停" : "播放"} title={playing ? "暂停" : "播放"}>
				{#if playing}
					<svg viewBox="0 0 24 24" width="16" height="16" fill="currentColor"><path d="M6 5h4v14H6zm8 0h4v14h-4z" /></svg>
				{:else}
					<svg viewBox="0 0 24 24" width="16" height="16" fill="currentColor"><path d="M8 5v14l11-7z" /></svg>
				{/if}
			</button>
			<input
				class="bar"
				type="range"
				min="0"
				max="1000"
				step="1"
				value={progress}
				on:input={seek}
				aria-label="播放进度"
			/>
			<span class="time">{fmt(currentTime)} / {fmt(duration)}</span>
			<button class="ctrl" on:click={next} aria-label="下一首" title="下一首">
				<svg viewBox="0 0 24 24" width="16" height="16" fill="currentColor"><path d="M6 6h2v12H6zm3.5 6l8.5 6V6z" /></svg>
			</button>
		</div>
		{#if errorMsg}<span class="err">{errorMsg}</span>{/if}
		<audio
			bind:this={audio}
			on:timeupdate={onTimeUpdate}
			on:loadedmetadata={onLoaded}
			on:ended={onEnded}
			on:error={onError}
			preload="none"
		></audio>
	</div>
{/if}

<style>
	.music-player {
		position: fixed;
		right: 1rem;
		bottom: 1rem;
		z-index: 60;
		width: 15.5rem;
		padding: 0.6rem 0.75rem;
		border-radius: 0.9rem;
		background: var(--card-bg);
		border: 1px solid var(--line-divider);
		box-shadow: 0 4px 18px rgb(0 0 0 / 0.12);
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.8rem;
	}

	.top {
		display: flex;
		align-items: baseline;
		gap: 0.4rem;
		overflow: hidden;
	}

	.title {
		font-weight: 600;
		color: rgb(0 0 0 / 0.75);
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	:global(.dark) .title {
		color: rgb(255 255 255 / 0.8);
	}

	.artist {
		color: rgb(0 0 0 / 0.45);
		white-space: nowrap;
	}

	:global(.dark) .artist {
		color: rgb(255 255 255 / 0.45);
	}

	.row {
		display: flex;
		align-items: center;
		gap: 0.35rem;
	}

	.ctrl {
		width: 1.7rem;
		height: 1.7rem;
		border-radius: 0.5rem;
		display: flex;
		align-items: center;
		justify-content: center;
		color: var(--primary);
		background: var(--btn-regular-bg);
		flex: none;
	}

	.ctrl:hover {
		background: var(--btn-regular-bg-hover);
	}

	.bar {
		flex: 1;
		min-width: 0;
		accent-color: var(--primary);
		height: 1rem;
	}

	.time {
		font-size: 0.7rem;
		color: rgb(0 0 0 / 0.45);
		font-variant-numeric: tabular-nums;
		white-space: nowrap;
	}

	:global(.dark) .time {
		color: rgb(255 255 255 / 0.45);
	}

	.err {
		color: #e5484d;
		font-size: 0.7rem;
	}

	/* 移动端不显示播放器 */
	@media (max-width: 767px) {
		.music-player {
			display: none;
		}
	}
</style>
