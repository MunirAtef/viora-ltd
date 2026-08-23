<script lang="ts">
	// The company mark: a punched voucher with a V torn through it. Inline so it takes the
	// colour of whatever it sits in, and so it never loads as a stray request.
	let { size = 32 }: { size?: number } = $props();
	const id = 'notch-' + Math.random().toString(36).slice(2, 8);
</script>

<svg width={size} height={(size * 3) / 4} viewBox="0 0 32 24" aria-hidden="true">
	<mask id={id}>
		<rect x="1" y="0" width="30" height="24" fill="#fff" />
		<circle cx="1" cy="12" r="3.5" fill="#000" />
		<circle cx="31" cy="12" r="3.5" fill="#000" />
	</mask>
	<rect x="1" y="0" width="30" height="24" fill="currentColor" mask="url(#{id})" />
	<path d="M10 6.5 16 17.5 22 6.5" fill="none" stroke="var(--color-ground)" stroke-width="3" />
</svg>
