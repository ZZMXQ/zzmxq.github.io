<script lang="ts">
	type Post = { date: string; title: string; url: string };
	type DayCell = { key: string; count: number } | null;

	export let posts: Post[] = [];

	function dateKey(d: Date): string {
		const m = String(d.getMonth() + 1).padStart(2, "0");
		const day = String(d.getDate()).padStart(2, "0");
		return `${d.getFullYear()}-${m}-${day}`;
	}

	let selectedYear: number = new Date().getFullYear();
	let selectedDay = "";

	$: byDate = posts.reduce<Record<string, Post[]>>((map, post) => {
		const k = post.date.slice(0, 10);
		if (!map[k]) map[k] = [];
		map[k].push(post);
		return map;
	}, {});

	$: years = Array.from(
		new Set(
			posts
				.map((p) => Number(p.date.slice(0, 4)))
				.filter((n) => !Number.isNaN(n)),
		),
	).sort((a, b) => b - a);

	$: if (years.length > 0 && !years.includes(selectedYear)) {
		selectedYear = years[0];
		selectedDay = "";
	}

	function buildCells(year: number): DayCell[] {
		const cells: DayCell[] = [];
		const first = new Date(year, 0, 1);
		for (let i = 0; i < first.getDay(); i++) cells.push(null);
		const cursor = new Date(year, 0, 1);
		while (cursor.getFullYear() === year) {
			const k = dateKey(cursor);
			cells.push({ key: k, count: (byDate[k] ?? []).length });
			cursor.setDate(cursor.getDate() + 1);
		}
		return cells;
	}

	$: cells = buildCells(selectedYear);
	$: selectedPosts = selectedDay ? (byDate[selectedDay] ?? []) : [];

	function level(n: number): number {
		if (n <= 0) return 0;
		if (n === 1) return 1;
		if (n === 2) return 2;
		return 3;
	}
</script>

<div class="calendar-panel">
	<div class="calendar-head">
		<div class="years">
			{#each years as year}
				<button
					class:active={year === selectedYear}
					on:click={() => {
						selectedYear = year;
						selectedDay = "";
					}}
				>
					{year}
				</button>
			{/each}
		</div>
		<div class="legend">
			<span>少</span>
			<i class="cell l0"></i>
			<i class="cell l1"></i>
			<i class="cell l2"></i>
			<i class="cell l3"></i>
			<span>多</span>
		</div>
	</div>

	{#if posts.length === 0}
		<p class="hint">还没有文章，写点东西吧。</p>
	{:else}
		<div class="grid" role="grid" aria-label={`${selectedYear} 年发文日历`}>
			{#each cells as cell}
				{#if cell}
					<button
						class="cell"
						class:l0={level(cell.count) === 0}
						class:l1={level(cell.count) === 1}
						class:l2={level(cell.count) === 2}
						class:l3={level(cell.count) === 3}
						class:selected={cell.key === selectedDay}
						title={`${cell.key}：${cell.count} 篇`}
						aria-label={`${cell.key}，${cell.count} 篇文章`}
						on:click={() => {
							if (cell.count > 0) selectedDay = cell.key;
						}}
					></button>
				{:else}
					<span class="cell blank"></span>
				{/if}
			{/each}
		</div>

		{#if selectedDay}
			<div class="day-posts">
				<h3>{selectedDay} 的文章</h3>
				<ul>
					{#each selectedPosts as post}
						<li><a href={post.url}>{post.title}</a></li>
					{/each}
				</ul>
			</div>
		{:else}
			<p class="hint">点击有文章的格子，查看当天的文章</p>
		{/if}
	{/if}
</div>

<style>
	.calendar-panel {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.calendar-head {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: 0.75rem;
	}

	.years {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.years button {
		padding: 0.25rem 0.75rem;
		border-radius: 0.5rem;
		font-size: 0.875rem;
		color: rgb(0 0 0 / 0.6);
		background: var(--btn-regular-bg);
		transition: all 0.2s;
	}

	:global(.dark) .years button {
		color: rgb(255 255 255 / 0.7);
	}

	.years button.active {
		color: var(--btn-content);
		background: var(--primary);
	}

	.legend {
		display: flex;
		align-items: center;
		gap: 0.25rem;
		font-size: 0.75rem;
		color: rgb(0 0 0 / 0.45);
	}

	:global(.dark) .legend {
		color: rgb(255 255 255 / 0.45);
	}

	.grid {
		display: grid;
		grid-auto-flow: column;
		grid-template-rows: repeat(7, 12px);
		gap: 3px;
		overflow-x: auto;
		padding-bottom: 4px;
	}

	.cell {
		display: block;
		width: 12px;
		height: 12px;
		padding: 0;
		border: 0;
		border-radius: 3px;
		background: color-mix(in oklab, var(--primary) 10%, transparent);
	}

	.cell.blank {
		background: transparent;
	}

	.cell.l1 {
		background: color-mix(in oklab, var(--primary) 35%, transparent);
	}

	.cell.l2 {
		background: color-mix(in oklab, var(--primary) 65%, transparent);
	}

	.cell.l3 {
		background: var(--primary);
	}

	.cell.selected {
		outline: 2px solid var(--primary);
		outline-offset: 1px;
	}

	.hint {
		font-size: 0.85rem;
		color: rgb(0 0 0 / 0.5);
	}

	:global(.dark) .hint {
		color: rgb(255 255 255 / 0.5);
	}

	.day-posts {
		border-top: 1px dashed var(--line-divider);
		padding-top: 0.75rem;
	}

	.day-posts h3 {
		font-size: 0.95rem;
		font-weight: 600;
		margin-bottom: 0.4rem;
	}

	.day-posts ul {
		list-style: none;
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
		padding: 0;
		margin: 0;
	}

	.day-posts a {
		color: var(--primary);
		font-size: 0.9rem;
	}

	.day-posts a:hover {
		text-decoration: underline;
	}
</style>
