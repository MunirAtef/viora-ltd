<script lang="ts">
	import { bankAccounts } from '$lib/bank';
	import { contact } from '$lib/contact';
	import Stars from '$lib/components/Stars.svelte';
	import mastercard from '$lib/assets/mastercard.png';
	import visa from '$lib/assets/visa.png';
	import { countryName, flag } from '$lib/countries';
	import { t } from '$lib/i18n';
	import type { PaymentMethod, Status } from '$lib/orders';
	let { data, form } = $props();

	// the stamp is the company's own hand: green for what it has honoured, red while money is
	// still owed, grey for an order that is closed and no longer means anything
	const tone: Record<Status, string> = {
		awaiting_payment: 'owed',
		paid: 'done',
		delivered: 'done',
		refunded: 'void',
		cancelled: 'void'
	};

	const m = $derived(t(data.lang));
	const o = $derived(data.order);
	const when = (d: string | null) => (d ? new Date(d).toLocaleString('en-GB') : '—');
	const wa = $derived(
		`https://wa.me/${contact.whatsapp.replace(/\D/g, '')}?text=` +
			encodeURIComponent(`${o.ref} — ${o.amount} ${o.currency}`)
	);
</script>

<svelte:head><title>{m.order.title(data.order.ref)} | VIORA DIGITAL LIMITED</title></svelte:head>

<div class="mx-auto max-w-3xl px-5 py-12">
	<a href="/account" class="text-sm text-muted hover:text-brand">{m.common.arrow} {m.order.backToOrders}</a>

	<div class="mt-3 flex flex-wrap items-center justify-between gap-3">
		<h1 class="tabular text-2xl sm:text-3xl">{o.ref}</h1>
		<span class="stamp text-sm" data-tone={tone[o.status as Status]}>
			{m.status[o.status as Status]}
		</span>
	</div>

	<!-- The receipt: everything a customer or a payment provider needs to identify the sale. -->
	<div class="ticket mt-6 p-6">
		<p class="label mb-5">{m.order.title(o.ref)}</p>
		<dl class="grid gap-4 text-sm sm:grid-cols-2">
			<div><dt class="text-muted">{m.order.app}</dt><dd class="mt-1">{o.app}</dd></div>
			<div>
				<dt class="text-muted">{m.order.package}</dt>
				<dd class="tabular mt-1">{o.coins.toLocaleString('en')} {m.common.coins}</dd>
			</div>
			<div>
				<dt class="text-muted">{m.order.playerId}</dt>
				<dd class="tabular mt-1">{o.player_id}</dd>
			</div>
			<div>
				<dt class="text-muted">{m.order.country}</dt>
				<dd class="mt-1">{countryName(o.country_code, data.lang)}</dd>
			</div>
			<div>
				<dt class="text-muted">{m.order.total}</dt>
				<dd class="amount mt-1 text-2xl">{o.amount} <span class="text-base">{o.currency}</span></dd>
			</div>
			<div>
				<dt class="text-muted">{m.order.seller}</dt>
				<dd class="mt-1" dir="ltr">{contact.entity}</dd>
			</div>
		</dl>

		<dl class="tabular mt-6 space-y-1 border-t border-rule/60 pt-4 text-xs text-muted">
			<div>{m.order.placed}: {when(o.created_at)}</div>
			{#if o.paid_at}
				<div>
					{m.order.paid}: {when(o.paid_at)} · {m.payment[o.payment_method as PaymentMethod] ??
						o.payment_method}
				</div>
			{/if}
			{#if o.payment_ref}<div>{m.order.paymentRef}: {o.payment_ref}</div>{/if}
			{#if o.delivered_at}<div>{m.order.delivered}: {when(o.delivered_at)}</div>{/if}
		</dl>

		{#if o.note}
			<p class="mt-4 border-s-2 border-rule px-3 text-sm text-muted">{o.note}</p>
		{/if}
	</div>

	{#if o.status === 'awaiting_payment'}
		<div class="ticket mt-6 p-6">
			<div>
				<h2 class="font-display text-xl">{m.order.payTitle}</h2>
				<p class="mt-2 text-sm text-muted">{m.order.payBody(`${o.amount} ${o.currency}`, o.ref)}</p>
				<div class="mt-4 flex flex-wrap gap-3">
					<a href={wa} class="btn">
						{m.order.whatsapp}
					</a>
					<a href="tel:{contact.phone}" class="border border-rule px-6 py-2 hover:border-brand">
						{contact.phone}
					</a>
				</div>

				{#if o.has_proof}
					<div class="mt-6 border-t border-rule/60 pt-4">
						<h3 class="text-sm">{m.order.proofTitle}</h3>
						<p class="mt-1 text-xs text-muted">{m.order.proofNote}</p>
						<a href="/orders/{o.ref}/proof" target="_blank" rel="noopener" class="mt-3 block w-fit">
							<img
								src="/orders/{o.ref}/proof"
								alt={m.order.proofTitle}
								class="max-h-40 border border-rule/60"
							/>
						</a>
					</div>
				{/if}

				<div class="mt-6 border-t border-rule/60 pt-4">
					<h3 class="text-sm">{m.order.bankTitle}</h3>
					<p class="mt-1 text-xs text-muted">{m.order.bankNote}</p>
					<div class="mt-3 grid gap-4 sm:grid-cols-2">
						{#each bankAccounts as acc (acc.code)}
							<div class="border border-rule/60 p-4" dir="ltr">
								<p class="text-xs text-muted">
									{flag(acc.code)} {countryName(acc.code, data.lang)} · {acc.currencies}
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
				</div>

				<!-- ponytail: the gateway edge. When Stripe keys exist, these marks become a checkout
				     button and the webhook flips the order to 'paid' instead of the admin. -->
				<div class="mt-6 flex items-center gap-3 border-t border-rule/60 pt-4">
					<img src={visa} alt="Visa" width="32" height="32" class="h-7 w-7 rounded opacity-60" />
					<img
						src={mastercard}
						alt="Mastercard"
						width="32"
						height="32"
						class="h-7 w-7 rounded opacity-60"
					/>
					<span class="text-xs text-muted">{m.order.cardSoon}</span>
				</div>
				<p class="mt-3 text-xs text-muted">{m.order.noCharge}</p>
			</div>
		</div>

		<form method="POST" action="?/cancel" class="mt-4">
			<button class="border border-rule px-6 py-2 text-sm text-muted hover:border-red-400">
				{m.order.cancel}
			</button>
		</form>
	{:else if o.status === 'paid'}
		<p class="ticket mt-6 p-6 text-sm"><span>{m.order.paidBanner}</span></p>
	{:else if o.status === 'delivered'}
		<div class="ticket mt-6 p-6 text-sm">
			<div class="flex flex-wrap items-center justify-between gap-4">
				<p>{m.order.deliveredBanner(o.player_id)}</p>
				<a
					href="/orders/{o.ref}/invoice"
					class="btn"
				>
					{m.order.invoice}
				</a>
			</div>
		</div>

		<!-- the only place a review can start: a delivered order belonging to the person asking -->
		<div id="review" class="ticket mt-4 scroll-mt-24 p-6">
			<div>
				{#if o.review}
					<h2 class="font-display text-xl">{m.reviews.yours}</h2>
					<p class="mt-2"><Stars rating={o.review.rating} /></p>
					{#if o.review.body}<p class="mt-2 text-sm text-muted">{o.review.body}</p>{/if}
				{:else}
					<h2 class="font-display text-xl">{m.reviews.formTitle}</h2>
					<form method="POST" action="?/review" class="mt-3 space-y-3">
						<label class="block max-w-xs">
							<span class="text-sm text-muted">{m.reviews.rating}</span>
							<select name="rating" required class="field mt-1">
								{#each [5, 4, 3, 2, 1] as n (n)}
									<option value={n}>{'★'.repeat(n)} {n}/5</option>
								{/each}
							</select>
						</label>
						<label class="block">
							<span class="text-sm text-muted">{m.reviews.body}</span>
							<textarea name="body" rows="3" maxlength="600" class="field mt-1"></textarea>
						</label>
						<p class="text-xs text-muted">{m.reviews.formNote}</p>
						<button class="btn">
							{m.reviews.submit}
						</button>
					</form>
				{/if}
			</div>
		</div>
	{/if}

	{#if form?.reviewed}
		<p class="mt-4 border-s-2 border-brand bg-brand/10 px-4 py-3 text-sm">{m.reviews.thanks}</p>
	{/if}

	{#if form?.message}
		<p class="mt-4 border-s-2 border-red-400 bg-red-400/10 px-4 py-3 text-sm text-red-300">
			{form.message}
		</p>
	{/if}

	<p class="mt-8 text-xs text-muted">
		<a href="/legal/refund" class="hover:text-brand">{m.order.refundPolicy}</a>
		·
		<a href="/legal/delivery" class="hover:text-brand">{m.order.deliveryPolicy}</a>
		·
		<a href="/legal/terms" class="hover:text-brand">{m.order.terms}</a>
	</p>
</div>
