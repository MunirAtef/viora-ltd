<script lang="ts">
	import { bankAccounts } from '$lib/bank';
	import { countryName, flag } from '$lib/countries';
	import { t, type Lang } from '$lib/i18n';
	let { lang }: { lang: Lang } = $props();

	const m = $derived(t(lang));
</script>

<h3 class="text-sm">{m.bank.title}</h3>
<p class="mt-1 text-xs text-muted">{m.bank.note}</p>
<div class="mt-3 grid gap-4 sm:grid-cols-2">
	{#each bankAccounts as acc (acc.code)}
		<div class="border border-rule/60 p-4" dir="ltr">
			<p class="text-xs text-muted">
				{flag(acc.code)} {countryName(acc.code, lang)} · {acc.currencies}
			</p>
			<dl class="mt-2 space-y-1 text-sm">
				{#each acc.rows as [label, value] (label)}
					<div>
						<dt class="text-xs text-muted">{label}</dt>
						<dd class="tabular break-words select-all">{value}</dd>
					</div>
				{/each}
			</dl>
		</div>
	{/each}
</div>
