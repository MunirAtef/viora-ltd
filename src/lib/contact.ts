export const contact = {
	// the seller on invoices and card statements
	entity: 'VIORA DIGITAL LIMITED',
	entityAddress: [
		'Unit 1603, 16th Floor, The L. Plaza',
		'367–375 Queen’s Road Central',
		'Sheung Wan, Hong Kong'
	],
	taxId: '81085693', // Business Registration Number
	phone: '+1 234 279 6813',
	whatsapp: '+1 234 279 6813',
	email: 'contact@viora.ltd',
	// single company office
	offices: [
		{
			flag: '🇭🇰',
			name: 'VIORA DIGITAL LIMITED',
			address: 'Unit 1603, 16th Floor, The L. Plaza, 367–375 Queen’s Road Central, Sheung Wan, Hong Kong'
		}
	],
	hours: {
		en: 'Support is available 24 hours a day, every day',
		ar: 'الدعم متاح على مدار 24 ساعة طوال أيام الأسبوع'
	},
	mapUrl: '', // e.g. a Google Maps embed URL

	// remittance details printed on the invoice — one account per region
	banks: [
		{
			region: 'Hong Kong',
			rows: [
				['Account name', 'VIORA DIGITAL LIMITED'],
				['Account number', '79680243896'],
				['Bank', 'DBS Bank (Hong Kong) Limited (016)'],
				['Branch code', '478'],
				['SWIFT/BIC', 'DHBKHKHH'],
				['Bank address', "G/F, The Center, 99 Queen's Road Central, Central, 000, Hong Kong"]
			]
		},
		{
			region: 'United Kingdom',
			rows: [
				['Account name', 'VIORA DIGITAL LIMITED'],
				['Account number', '92571385'],
				['Sort code', '60-84-64'],
				['IBAN', 'GB78 TRWI 6084 6492 5713 85'],
				['SWIFT/BIC', 'TRWIGB2LXXX'],
				['Bank address', 'Worship Square, 65 Clifton Street, London, EC2A 4JE, United Kingdom']
			]
		},
		{
			region: 'United States',
			rows: [
				['Account name', 'VIORA DIGITAL LIMITED'],
				['Account number', '615505448676929'],
				['Routing (wire & ACH)', '084009519'],
				['SWIFT/BIC', 'TRWIUS35XXX'],
				['Bank address', 'Wise US Inc, 108 W 13th St, Wilmington, DE, 19801, United States']
			]
		}
	]
};
