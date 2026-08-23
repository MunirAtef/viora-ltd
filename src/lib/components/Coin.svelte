<script lang="ts">
	// A coin, cut like a stone: an outer diamond with a solid table inside it. Stroked in
	// currentColor so it takes whatever ink the card it sits on is printed in.
	let { size = 20, class: cls = '' }: { size?: number; class?: string } = $props();
</script>

<svg
	width={size}
	height={size}
	viewBox="0 0 24 24"
	fill="none"
	aria-hidden="true"
	class={cls}
	stroke="currentColor"
	stroke-width="1.6"
	stroke-linejoin="round"
>
	<path d="M12 2 22 12 12 22 2 12Z" />
	<path d="M12 7.5 16.5 12 12 16.5 7.5 12Z" fill="currentColor" opacity=".35" stroke="none" />
</svg>
