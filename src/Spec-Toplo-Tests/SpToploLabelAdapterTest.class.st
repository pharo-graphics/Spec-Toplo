Class {
	#name : #SpToploLabelAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'label'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #running }
SpToploLabelAdapterTest >> setUp [

	super setUp.
	label := (SpLabelPresenter newApplication: application)
		         label: 'Text';
		         yourself
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayBackgroundColorFillsAnEmptyLabel [

	label
		label: '';
		displayBackgroundColor: [ Color green ].
	label open.
	self waitUntilUIRedrawed.
	self assert: label adapter widget background equals: Color green asBlBackground
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayBackgroundColorReceivesTheLabel [

	label displayBackgroundColor: [ :text | text = 'Text' ifTrue: [ Color green ] ].
	label open.
	self waitUntilUIRedrawed.
	self assert: label adapter backgroundColor equals: Color green
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayBlocksAreEvaluatedOnceForEachText [

	| texts |
	texts := OrderedCollection new.
	label
		label: 'Text';
		displayColor: [ :text |
			texts add: text.
			Color red ].
	label build.
	self assert: texts asArray equals: #( 'Text' ).

	label label: 'Other'.
	self assert: texts asArray equals: #( 'Text' 'Other' )
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayBlocksReceiveTheLocalizedLabel [

	| receivedText |
	label
		label: (SpTestLocalizedString from: 'label');
		displayBold: [ :text |
			receivedText := text.
			false ].
	label build.
	self assert: receivedText equals: label adapter label
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayBlocksThatAnswerNilGiveBackTheLookOfTheTheme [

	| attributesOfTheTheme |
	label
		displayColor: [ :text | text = 'Error' ifTrue: [ Color red ] ];
		displayBold: [ :text | text = 'Error' ifTrue: [ true ] ];
		displayItalic: [ :text | text = 'Error' ifTrue: [ true ] ];
		displayUnderline: [ :text | text = 'Error' ifTrue: [ true ] ];
		displayStrikethrough: [ :text | text = 'Error' ifTrue: [ true ] ];
		displayBackgroundColor: [ :text | text = 'Error' ifTrue: [ Color yellow ] ].
	label open.
	self waitUntilUIRedrawed.
	attributesOfTheTheme := label adapter textAttributes asSet.
	label label: 'Error'.
	self waitUntilUIRedrawed.
	self deny: label adapter textAttributes asSet equals: attributesOfTheTheme.

	label label: 'Text'.
	self waitUntilUIRedrawed.
	self assert: label adapter textAttributes asSet equals: attributesOfTheTheme.
	self assert: label adapter widget background isTransparent
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayBold [

	label displayBold: [ true ].
	label open.
	self waitUntilUIRedrawed.
	self assertCollection: label adapter textAttributes includesAll: { BlFontWeightAttribute bold }
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayColor [

	label displayColor: [ Color red ].
	label open.
	self waitUntilUIRedrawed.
	self assert: (backend colorOfTextWith: label adapter textAttributes) equals: Color red
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayColorReplacesTheColorsOfTheText [

	label
		label: ('Text' asText
			 addAttribute: (TextColor color: Color red);
			 yourself);
		displayColor: [ Color blue ].
	label open.
	self waitUntilUIRedrawed.
	self assert: (backend colorOfTextWith: label adapter textAttributes) equals: Color blue
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayItalic [

	label displayItalic: [ true ].
	label open.
	self waitUntilUIRedrawed.
	self assertCollection: label adapter textAttributes includesAll: { BlFontEmphasisAttribute italic }
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayStylesDoNotChangeATextOfBloc [

	| text |
	text := 'Text' asRopedText
		        foreground: Color red;
		        yourself.
	label
		label: text;
		displayColor: [ Color blue ];
		displayItalic: [ true ];
		displayUnderline: [ true ].
	label open.
	self waitUntilUIRedrawed.
	self assert: (backend colorOfTextWith: label adapter textAttributes) equals: Color blue.
	self assertCollection: text iterator attributes hasSameElements: { (BlTextForegroundAttribute paint: Color red) }
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayStylesFollowTheLabel [

	label
		displayBold: [ :text | text = 'Text' ];
		displayUnderline: [ :text | text = 'Text' ].
	label open.
	self waitUntilUIRedrawed.
	label label: 'Other'.
	self waitUntilUIRedrawed.
	self denyCollection: label adapter textAttributes includesAny: {
		BlFontWeightAttribute bold.
		BlTextDecorationAttribute new underline }
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayUnderlineAndStrikethrough [

	label
		displayUnderline: [ true ];
		displayStrikethrough: [ true ].
	label open.
	self waitUntilUIRedrawed.
	self assertCollection: label adapter textAttributes includesAll: { (BlTextDecorationAttribute new
		 underline;
		 lineThrough;
		 yourself) }
]

{ #category : #tests }
SpToploLabelAdapterTest >> testFontIsTheOneThatDrawsTheText [

	| font |
	label
		displayBold: [ true ];
		displayItalic: [ true ].
	label open.
	self waitUntilUIRedrawed.
	font := label adapter font.
	self assert: font familyName equals: AeFontManager defaultFontFamilyName.
	self assert: font fontWeight equals: BlFontWeight bold.
	self assert: font fontSlant equals: BlFontSlant italic
]

{ #category : #tests }
SpToploLabelAdapterTest >> testLabelAndHelpFollowTheLocale [

	| localizedApplication |
	localizedApplication := SpTestApplicationWithLocale new.
	localizedApplication useBackend: #Toplo.
	label := (SpLabelPresenter newApplication: localizedApplication)
		         label: (SpTestLocalizedString from: 'label');
		         help: (SpTestLocalizedString from: 'help');
		         yourself.
	label build.
	self assert: label adapter label equals: 'label[en-US](1)'.
	self assert: label adapter helpText equals: 'help[en-US](1)'.

	localizedApplication locale: (Locale isoLanguage: 'de' isoCountry: 'DE').
	label localeChanged.
	self assert: label adapter label equals: 'label[de-DE](2)'.
	self assert: label adapter helpText equals: 'help[de-DE](2)'
]

{ #category : #tests }
SpToploLabelAdapterTest >> testLabelThatDoesNotWrapAnymoreShowsOneLine [

	label
		label: 'Two' , String cr , 'lines';
		beWrap.
	label open.
	self waitUntilUIRedrawed.
	self assert: label adapter numberOfLines equals: 2.

	label beNotWrap.
	self waitUntilUIRedrawed.
	self assert: label adapter numberOfLines equals: 1
]

{ #category : #tests }
SpToploLabelAdapterTest >> testLabelWithoutItsDisplayBlocksHasTheLookOfTheThemeAgain [

	| attributesOfTheTheme |
	label open.
	self waitUntilUIRedrawed.
	attributesOfTheTheme := label adapter textAttributes asSet.
	label
		displayColor: [ Color red ];
		displayBold: [ true ];
		displayItalic: [ true ];
		displayUnderline: [ true ];
		displayStrikethrough: [ true ];
		displayBackgroundColor: [ Color yellow ];
		label: 'Error'.
	self waitUntilUIRedrawed.
	self deny: label adapter textAttributes asSet equals: attributesOfTheTheme.

	label
		displayColor: nil;
		displayBold: nil;
		displayItalic: nil;
		displayUnderline: nil;
		displayStrikethrough: nil;
		displayBackgroundColor: nil;
		label: 'Text'.
	self waitUntilUIRedrawed.
	self assert: label adapter textAttributes asSet equals: attributesOfTheTheme.
	self assert: label adapter widget background isTransparent
]

{ #category : #tests }
SpToploLabelAdapterTest >> testTextOfBlocKeepsItsLook [

	label label: ('Text' asRopedText
		 foreground: Color red;
		 yourself).
	label open.
	self waitUntilUIRedrawed.
	self assert: label adapter label equals: 'Text'.
	self assert: (backend colorOfTextWith: label adapter textAttributes) equals: Color red
]
