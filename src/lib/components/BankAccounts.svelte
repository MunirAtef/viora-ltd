<script lang="ts">
	import { contact } from '$lib/contact';
</script>

<!-- the same accounts printed on the invoice, so a customer can pay without asking -->
<div class="grid gap-5 sm:grid-cols-3" dir="ltr">
	{#each contact.banks as bank (bank.region)}
		<dl class="text-xs leading-snug">
			<p class="mb-1 font-semibold text-brand">{bank.region}</p>
			{#each bank.rows as [key, value] (key)}
				<div class="mt-1">
					<dt class="text-muted">{key}</dt>
					<dd class:tabular={!key.includes('address')}>{value}</dd>
				</div>
			{/each}
		</dl>
	{/each}
</div>
