<script lang="ts">
	import { bankAccounts } from '$lib/bank';
	import { countryName, flag } from '$lib/countries';
	import { t, type Lang } from '$lib/i18n';
	let { lang }: { lang: Lang } = $props();

	const m = $derived(t(lang));
</script>

<h3 class="label">{m.bank.title}</h3>
<p class="mt-1 text-xs text-muted">{m.bank.note}</p>

<!-- Three columns of typed account data, split by the same hairline the vouchers use. On a
     phone they stack and the rule turns horizontal. Always LTR: an IBAN is read out left to
     right whichever language the page is in. -->
<div class="mt-4 grid sm:grid-cols-3" dir="ltr">
	{#each bankAccounts as acc (acc.code)}
		<div
			class="border-t border-rule pt-5 first:border-t-0 first:pt-0 sm:border-t-0 sm:border-l sm:px-5 sm:pt-0 sm:first:border-l-0 sm:first:pl-0 sm:last:pr-0"
		>
			<p class="font-display text-brand">
				<span class="text-base">{flag(acc.code)}</span>
				{countryName(acc.code, lang)}
			</p>
			<p class="label mt-0.5">{acc.currencies}</p>
			<dl class="mt-3 space-y-2">
				{#each acc.rows as [label, value] (label)}
					<div>
						<dt class="label">{label}</dt>
						<dd class="tabular mt-0.5 text-sm break-words select-all">{value}</dd>
					</div>
				{/each}
			</dl>
		</div>
	{/each}
</div>
