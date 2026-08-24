<script lang="ts">
	// A brilliant-cut stone, face on: flat table across the top, crown facets down to the girdle,
	// pavilion tapering to a point. Stroked in currentColor so it takes whatever ink the card it
	// sits on is printed in; the table is filled so it still reads at small sizes.
	let { size = 30, class: cls = '' }: { size?: number; class?: string } = $props();
</script>

<svg
	width={size}
	height={size}
	viewBox="0 0 24 24"
	fill="none"
	aria-hidden="true"
	class={cls}
	stroke="currentColor"
	stroke-width="1.5"
	stroke-linejoin="round"
>
	<path d="M9 9 15 9 18 3 6 3Z" fill="currentColor" opacity=".3" stroke="none" />
	<path d="M6 3h12l4 6-10 12L2 9Z" />
	<path d="M2 9h20M6 3 9 9l3 12 3-12 3-6M9 9h6" opacity=".55" />
</svg>
