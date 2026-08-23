import { error } from '@sveltejs/kit';
import { sql } from '$lib/server/db';
import { t } from '$lib/i18n';

// the screenshot is private: only the customer who attached it and the admins can open it
export async function GET({ params, locals }) {
	const missing = t(locals.lang).errors.orderMissing;
	if (!locals.user) error(404, missing);
	const mine = locals.user.role === 'admin' ? sql`` : sql`and user_id = ${locals.user.id}`;
	const [row] = await sql`
		select payment_proof, payment_proof_type
		from orders where ref = ${params.ref} ${mine}`;
	if (!row?.payment_proof) error(404, missing);

	const type = row.payment_proof_type ?? 'application/octet-stream';
	return new Response(row.payment_proof, {
		headers: {
			'content-type': type,
			'content-disposition': `inline; filename="${params.ref}.${type.split('/')[1] ?? 'bin'}"`,
			'cache-control': 'private, max-age=3600'
		}
	});
}
