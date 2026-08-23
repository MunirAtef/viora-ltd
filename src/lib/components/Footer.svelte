<script lang="ts">
	import { contact } from '$lib/contact';
	import { legalNav } from '$lib/legal';
	import { t, type Lang } from '$lib/i18n';
	import Mark from '$lib/components/Mark.svelte';
	let { user, lang }: { user: App.Locals['user']; lang: Lang } = $props();

	const m = $derived(t(lang));
	const nav = $derived(legalNav(lang));
</script>

<footer class="no-print mt-24 border-t border-rule bg-card">
	<div class="mx-auto grid max-w-6xl grid-cols-2 gap-x-6 gap-y-9 px-5 py-10 md:grid-cols-4 md:gap-10 md:py-12">
		<div class="col-span-2 md:col-span-1">
			<div class="flex items-center gap-2.5 text-brand">
				<Mark size={30} />
				<span class="font-display text-lg font-extrabold tracking-[0.16em] text-ink">VIORA</span>
			</div>
			<p class="mt-3 max-w-xs text-sm leading-relaxed text-muted">{m.footer.blurb}</p>
		</div>

		<div>
			<h3 class="label">{m.footer.links}</h3>
			<ul class="mt-3 space-y-2 text-sm">
				<li><a href="/#apps" class="hover:text-brand">{m.nav.apps}</a></li>
				<li><a href="/#packages" class="hover:text-brand">{m.nav.packages}</a></li>
				{#if user?.role === 'admin'}
					<li><a href="/admin/orders" class="hover:text-brand">{m.footer.orders}</a></li>
				{:else}
					<li><a href="/account" class="hover:text-brand">{m.footer.myOrders}</a></li>
				{/if}
				<li><a href="/#contact" class="hover:text-brand">{m.nav.contact}</a></li>
			</ul>
		</div>

		<div>
			<h3 class="label">{m.footer.policies}</h3>
			<ul class="mt-3 space-y-2 text-sm">
				{#each nav as item (item.slug)}
					<li><a href="/legal/{item.slug}" class="hover:text-brand">{item.title}</a></li>
				{/each}
			</ul>
		</div>

		<div class="col-span-2 md:col-span-1">
			<h3 class="label">{m.footer.contact}</h3>
			<ul class="mt-3 space-y-2 text-sm">
				<li><a href="tel:{contact.phone}" class="tabular hover:text-brand">{contact.phone}</a></li>
				<li><a href="mailto:{contact.email}" class="hover:text-brand">{contact.email}</a></li>
				<li>{m.home.hours}: {contact.hours[lang]}</li>
			</ul>
		</div>
	</div>

	<!-- The registered entities behind the invoices; a payment provider looks for these. -->
	<div class="mx-auto max-w-6xl border-t border-rule px-5 py-6">
		<ul class="grid gap-3 text-xs leading-relaxed text-muted sm:grid-cols-2 md:grid-cols-3">
			{#each contact.offices as office (office.address)}
				<li dir="ltr">📍 <strong>{office.flag} {office.name}</strong><br />{office.address}</li>
			{/each}
		</ul>
	</div>

	<div class="border-t border-rule px-5 py-5 text-center text-xs text-muted">
		<p>© {new Date().getFullYear()} VIORA DIGITAL LIMITED — {m.footer.rights}</p>
		<p class="mx-auto mt-2 max-w-3xl leading-relaxed">{m.footer.disclaimer}</p>
	</div>
</footer>
