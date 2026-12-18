"
I test the Toplo adapter of `SpLabelPresenter`.
"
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
SpToploLabelAdapterTest >> testDisplayBackgroundColorReceivesTheLabel [

	label displayBackgroundColor: [ :text | text = 'Text' ifTrue: [ Color green ] ].
	label open.
	self waitUntilUIRedrawed.
	self assert: label adapter backgroundColor equals: Color green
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
	self assertCollection: label adapter textAttributes includesAll: { (BlTextForegroundAttribute paint: Color red) }
]

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayItalic [

	label displayItalic: [ true ].
	label open.
	self waitUntilUIRedrawed.
	self assertCollection: label adapter textAttributes includesAll: { BlFontEmphasisAttribute italic }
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
SpToploLabelAdapterTest >> testWrap [

	label beWrap.
	label build.
	self assert: label adapter widget isWrap.
	label beNotWrap.
	self deny: label adapter widget isWrap
]
