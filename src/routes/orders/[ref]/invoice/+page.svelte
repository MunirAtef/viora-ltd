<script lang="ts">
	import { bankAccounts } from '$lib/bank';
	import { contact } from '$lib/contact';
	import { messages } from '$lib/i18n';
	import { SERVICE_DEFAULT, type PaymentMethod } from '$lib/orders';
	let { data } = $props();

	const o = $derived(data.order);

	// A document must read identically wherever it is printed, so dates are pinned to the
	// company's timezone instead of the server's — otherwise the same invoice shows a
	// different day in a UTC container than it does on a machine in +03.
	const ZONE = 'Africa/Cairo';
	// ISO-ish dates read the same in every locale, which is what an invoice wants
	const day = (d: string | null) =>
		d ? new Date(d).toLocaleDateString('en-CA', { timeZone: ZONE }) : '—';
	const stamp = (d: string | null) =>
		d ? new Date(d).toLocaleString('en-GB', { timeZone: ZONE }) : '—';
	const money = $derived((n: string) => `${Number(n).toFixed(2)} ${o.currency}`);
	// the rest of the site names countries in Arabic; an English invoice names them in English
	const regions = new Intl.DisplayNames(['en'], { type: 'region' });
</script>

<svelte:head><title>Invoice {data.order.ref} | VIORA DIGITAL LIMITED</title></svelte:head>

<div class="mx-auto max-w-3xl px-5 py-12 print:max-w-full print:p-0">
	<div class="no-print mb-4 flex flex-wrap items-center justify-between gap-3">
		<a href="/orders/{o.ref}" class="text-sm text-muted hover:text-brand">← Order</a>
		<button
			onclick={() => window.print()}
			class="btn text-sm"
		>
			Print invoice
		</button>
	</div>

	<!-- Plain paper, English and LTR: printed as-is, never inheriting the site's dark theme.
	     One ink on the sheet — the house violet — used for the rules, the labels and nothing
	     else, so the numbers stay the only black thing a reader chases. -->
	<article class="paper bg-white text-black" dir="ltr">
		<div class="h-2 bg-[#4c2a85]"></div>

		<div class="p-6 sm:px-10 sm:pt-8 sm:pb-10 print:px-8 print:pt-6 print:pb-8">
			<header class="flex flex-wrap items-start justify-between gap-6">
				<div class="flex items-center gap-3">
					<img src="/mark.svg" alt="" width="56" height="42" class="h-10 w-14" />
					<div>
						<p class="font-display text-lg tracking-[0.12em]">VIORA DIGITAL LIMITED</p>
						<p class="ink-label mt-0.5">Digital services</p>
					</div>
				</div>
				<div class="text-right">
					<p class="font-display text-3xl tracking-[0.2em] text-[#4c2a85] print:text-2xl">
						INVOICE
					</p>
					<p class="tabular mt-1 text-sm">{o.ref}</p>
					{#if o.paid_at}
						<p
							class="mt-2 inline-block border-2 border-[#1d7a4c] px-2 py-0.5 text-xs font-semibold tracking-[0.18em] text-[#1d7a4c]"
						>
							PAID
						</p>
					{/if}
				</div>
			</header>

			<!-- Who, to whom, and for how much: the three questions a reader opens an invoice with. -->
			<section class="mt-8 grid gap-6 border-y border-neutral-300 py-5 sm:grid-cols-3 print:mt-6 print:py-4">
				<div>
					<h2 class="ink-label">From</h2>
					<p class="mt-1 text-sm font-semibold">{contact.entity}</p>
					<div class="mt-0.5 text-xs leading-relaxed text-neutral-600">
						{#each contact.entityAddress as line (line)}
							<p>{line}</p>
						{/each}
						<p>{contact.email}</p>
						<p class="tabular">{contact.phone}</p>
						{#if contact.taxId}
							<p class="tabular">Company No. {contact.taxId}</p>
						{/if}
					</div>
				</div>
				<div>
					<h2 class="ink-label">Bill to</h2>
					{#if o.name}<p class="mt-1 text-sm font-semibold">{o.name}</p>{/if}
					<div class="mt-0.5 text-xs leading-relaxed text-neutral-600">
						<p class="break-all">{o.email ?? '—'}</p>
						<p class="tabular">{o.phone}</p>
						<p>{regions.of(o.country_code) ?? o.country_code}</p>
					</div>
				</div>
				<div class="sm:text-right">
					<h2 class="ink-label">Amount paid</h2>
					<p class="tabular mt-1 text-3xl leading-none print:text-2xl">
						{Number(o.amount).toFixed(2)}
						<span class="text-base text-neutral-500">{o.currency}</span>
					</p>
					<dl class="mt-3 text-xs text-neutral-600 sm:flex sm:justify-end sm:gap-4">
						<div>
							<dt class="ink-label">Issued</dt>
							<dd class="tabular">{day(o.delivered_at)}</dd>
						</div>
						<div class="mt-1 sm:mt-0">
							<dt class="ink-label">Ordered</dt>
							<dd class="tabular">{day(o.created_at)}</dd>
						</div>
					</dl>
				</div>
			</section>

			<div class="mt-6 overflow-x-auto print:mt-5 print:overflow-visible">
				<table class="w-full border-collapse text-sm">
					<thead>
						<tr class="bg-[#4c2a85]/8 text-[#4c2a85]">
							<th class="th px-3 py-2 text-left">Description</th>
							<th class="th px-3 py-2 text-right">Rate</th>
							<th class="th px-3 py-2 text-right">Qty</th>
							<th class="th px-3 py-2 text-right">Line total</th>
						</tr>
					</thead>
					<tbody>
						<tr class="border-b border-neutral-200">
							<td class="px-3 py-4 print:py-3">
								{o.service ?? SERVICE_DEFAULT}
								<span class="mt-0.5 block text-xs text-neutral-500">
									{o.app} · {o.coins.toLocaleString('en')} coins · account {o.player_id}
								</span>
							</td>
							<td class="tabular px-3 py-4 text-right align-top">{money(o.amount)}</td>
							<td class="tabular px-3 py-4 text-right align-top">1</td>
							<td class="tabular px-3 py-4 text-right align-top">{money(o.amount)}</td>
						</tr>
					</tbody>
				</table>
			</div>

			<div class="mt-4 flex justify-end print:mt-3">
				<dl class="w-64 text-sm">
					<div class="flex justify-between py-1">
						<dt class="text-neutral-600">Subtotal</dt>
						<dd class="tabular">{money(o.amount)}</dd>
					</div>
					<div class="flex justify-between py-1">
						<dt class="text-neutral-600">VAT (0%)</dt>
						<dd class="tabular">{money('0')}</dd>
					</div>
					<div
						class="mt-1 flex justify-between border-t-2 border-[#4c2a85] bg-[#4c2a85]/8 px-2 py-2 font-semibold"
					>
						<dt>Total paid</dt>
						<dd class="tabular">{money(o.amount)}</dd>
					</div>
				</dl>
			</div>

			<section class="mt-6 grid gap-6 text-xs leading-relaxed text-neutral-600 sm:grid-cols-2 print:mt-5 print:leading-snug">
				<div>
					<h2 class="ink-label">Payment</h2>
					<p class="tabular mt-1">
						{messages.en.payment[o.payment_method as PaymentMethod] ?? o.payment_method ?? '—'}{#if o.payment_ref}, ref
							{o.payment_ref}{/if}
					</p>
					<p class="tabular">Received {stamp(o.paid_at)}</p>
					<p class="tabular">Delivered {stamp(o.delivered_at)}</p>
				</div>
				<div>
					<h2 class="ink-label">Notes</h2>
					<p class="mt-1">
						Digital service delivered electronically; no physical shipment is involved. The price is
						final in {o.currency} and inclusive of our fees. Refunds follow our published policy at
						vioraltd.net/legal/refund. Questions: {contact.email}.
					</p>
				</div>
			</section>

			<section class="mt-6 border-t border-neutral-300 pt-4 print:mt-5">
				<h2 class="ink-label">Our bank accounts</h2>
				<div class="mt-2 grid grid-cols-3 text-xs">
					{#each bankAccounts as acc (acc.code)}
						<div
							class="border-l border-neutral-200 px-3 leading-relaxed first:border-l-0 first:pl-0 last:pr-0 print:leading-snug"
						>
							<p class="font-semibold text-[#4c2a85]">
								{regions.of(acc.code) ?? acc.code} · {acc.currencies}
							</p>
							<dl>
								{#each acc.rows as [label, value] (label)}
									<div class="mt-1">
										<dt class="ink-label">{label}</dt>
										<dd class="tabular break-words">{value}</dd>
									</div>
								{/each}
							</dl>
						</div>
					{/each}
				</div>
			</section>

			<p class="mt-6 border-t border-neutral-300 pt-3 text-center text-xs text-neutral-500 print:mt-5">
				Thank you for your business · issued electronically by {contact.entity} and valid without a
				signature.
			</p>
		</div>
	</article>
</div>

<style>
	/* The page chrome is stripped globally in app.css. The sheet itself prints exactly as it looks
	   on screen, so it keeps its padding and asks the browser not to drop its colours. */
	.paper {
		-webkit-print-color-adjust: exact;
		print-color-adjust: exact;
	}

	/* The column heads carry the violet ink themselves, so they only borrow the small-caps cut. */
	.paper :global(.th) {
		font-size: 0.625rem;
		letter-spacing: 0.14em;
		text-transform: uppercase;
		font-weight: 600;
	}

	/* The invoice's own small-caps mark. The site's .label is tuned for the dark stock; on paper
	   it needs the darker ink and a size that survives a laser printer. */
	.paper :global(.ink-label) {
		font-size: 0.625rem;
		letter-spacing: 0.14em;
		text-transform: uppercase;
		color: #6b6478;
		font-weight: 500;
	}
</style>
