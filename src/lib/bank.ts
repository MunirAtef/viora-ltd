/**
 * The company's receiving accounts, transcribed from the bank's own detail sheets.
 * Field labels stay English in both languages: an IBAN and a sort code are read off and
 * typed into a bank form as-is, so the block renders LTR wherever it appears.
 */
export const bankAccounts = [
	{
		code: 'GB',
		currencies: 'GBP',
		rows: [
			['Account holder', 'VIORA DIGITAL LIMITED'],
			['Account number', '90822496'],
			['Sort code', '60-84-64'],
			['IBAN', 'GB93 TRWI 6084 6490 8224 96']
		]
	},
	{
		code: 'BE',
		currencies: 'EUR',
		rows: [
			['Account holder', 'VIORA DIGITAL LIMITED'],
			['IBAN', 'BE50 9059 5784 7018']
		]
	},
	{
		code: 'HK',
		currencies: 'USD, CNY, EUR',
		rows: [
			['Account holder', 'VIORA DIGITAL LIMITED'],
			['Account number', '79680253428'],
			['Bank name and code', 'DBS Bank (Hong Kong) Limited (016)'],
			['Branch code', '478']
		]
	}
];
