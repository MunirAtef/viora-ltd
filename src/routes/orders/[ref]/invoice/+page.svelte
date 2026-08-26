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

	<!-- Plain paper, English and LTR: printed as-is, never inheriting the site's dark theme. -->
	<article class="paper bg-white p-6 text-black sm:p-10 print:p-6" dir="ltr">
		<header class="flex flex-wrap items-start justify-between gap-6">
			<div class="flex items-center gap-3">
				<img src="/mark.svg" alt="" width="56" height="42" class="h-10 w-14" />
				<div>
					<p class="font-display text-xl tracking-[0.12em]">VIORA DIGITAL LIMITED</p>
					<p class="mt-1 text-xs text-neutral-500">Digital services</p>
				</div>
			</div>
			<div class="text-right text-xs leading-relaxed text-neutral-600">
				<p class="font-semibold text-neutral-800">{contact.entity}</p>
				{#each contact.entityAddress as line (line)}
					<p>{line}</p>
				{/each}
				<p>{contact.email}</p>
				<p class="tabular">{contact.phone}</p>
				{#if contact.taxId}
					<p class="tabular">VAT / Company No. {contact.taxId}</p>
				{/if}
			</div>
		</header>

		<section class="mt-8 grid grid-cols-2 gap-6 sm:mt-10 sm:grid-cols-4 print:mt-6 print:gap-4">
			<div>
				<h2 class="text-sm text-[#4c2a85]">Bill To</h2>
				{#if o.name}<p class="mt-1 text-sm">{o.name}</p>{/if}
				<p class="text-sm break-all text-neutral-600">{o.email ?? '—'}</p>
				<p class="tabular text-sm text-neutral-600">{o.phone}</p>
				<p class="text-sm text-neutral-600">
					{regions.of(o.country_code) ?? o.country_code}
				</p>
			</div>
			<div>
				<h2 class="text-sm text-[#4c2a85]">Date of Issue</h2>
				<p class="tabular mt-1 text-sm">{day(o.delivered_at)}</p>
				<h2 class="mt-3 text-sm text-[#4c2a85]">Order Date</h2>
				<p class="tabular mt-1 text-sm">{day(o.created_at)}</p>
			</div>
			<div>
				<h2 class="text-sm text-[#4c2a85]">Invoice Number</h2>
				<p class="tabular mt-1 text-sm">{o.ref}</p>
			</div>
			<div class="text-right">
				<h2 class="text-sm text-[#4c2a85]">Amount Paid ({o.currency})</h2>
				<p class="tabular mt-1 text-3xl print:text-2xl">{Number(o.amount).toFixed(2)}</p>
			</div>
		</section>

		<div class="mt-10 overflow-x-auto print:mt-4">
		<table class="w-full border-collapse text-sm">
			<thead>
				<tr class="border-y border-neutral-300 text-xs text-neutral-500">
					<th class="py-2 text-left font-normal">Description</th>
					<th class="py-2 text-right font-normal">Rate</th>
					<th class="py-2 text-right font-normal">Qty</th>
					<th class="py-2 text-right font-normal">Line Total</th>
				</tr>
			</thead>
			<tbody>
				<tr class="border-b border-neutral-200">
					<td class="py-4 print:py-3">{o.service ?? SERVICE_DEFAULT}</td>
					<td class="tabular py-4 text-right">{money(o.amount)}</td>
					<td class="tabular py-4 text-right">1</td>
					<td class="tabular py-4 text-right">{money(o.amount)}</td>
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
				<div class="mt-1 flex justify-between border-t border-neutral-300 py-2 font-semibold">
					<dt>Total</dt>
					<dd class="tabular">{money(o.amount)}</dd>
				</div>
			</dl>
		</div>

		<section class="mt-10 text-xs leading-relaxed text-neutral-600 print:mt-4 print:leading-snug">
			<h2 class="text-neutral-800">Notes</h2>
			<p class="tabular mt-2">
				Paid by {messages.en.payment[o.payment_method as PaymentMethod] ?? o.payment_method ?? '—'}{#if o.payment_ref}, reference
					{o.payment_ref}{/if} on
				{stamp(o.paid_at)}
			</p>
			<p class="tabular">
				Delivered on {stamp(o.delivered_at)} · account reference {o.player_id}
			</p>
			<p class="mt-2">
				This is a digital service delivered electronically; no physical shipment is involved. The
				price is final in {o.currency} and inclusive of our fees. Refunds are governed by our
				published policy at vioraltd.net/legal/refund. Questions: {contact.email}.
			</p>
			<p class="mt-2">This invoice is issued electronically and is valid without a signature.</p>
		</section>

		<section class="mt-8 break-inside-avoid text-xs print:mt-4">
			<h2 class="text-neutral-800">Our bank accounts</h2>
			<div class="mt-2 grid grid-cols-3 gap-4">
				{#each bankAccounts as acc (acc.code)}
					<dl class="leading-relaxed text-neutral-600 print:leading-snug">
						<p class="text-neutral-800">
							{regions.of(acc.code) ?? acc.code} · {acc.currencies}
						</p>
						{#each acc.rows as [label, value] (label)}
							<div class="flex gap-2">
								<dt class="shrink-0 text-neutral-500">{label}</dt>
								<dd class="tabular break-words text-neutral-800">{value}</dd>
							</div>
						{/each}
					</dl>
				{/each}
			</div>
		</section>
	</article>
</div>

<style>
	/* The page chrome is stripped globally in app.css. The sheet itself prints exactly as it looks
	   on screen, so it keeps its padding and asks the browser not to drop its colours. */
	.paper {
		-webkit-print-color-adjust: exact;
		print-color-adjust: exact;
	}
</style>
