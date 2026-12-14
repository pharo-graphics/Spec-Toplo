Class {
	#name : #SpToploListAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'listPresenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #'test - building' }
SpToploListAdapterTest >> buildListPresenter [

	listPresenter := SpListPresenter new items: { #a. #b. #c }.
	listPresenter application: application.
	listPresenter open.
	self waitUntilUIRedrawed.
	^ listPresenter
]

{ #category : #accessing }
SpToploListAdapterTest >> elementOf: anItem [
	"Answer the element that shows anItem."

	^ (listPresenter adapter widget nodes detect: [ :node | node holder dataItem = anItem ]) children first
]

{ #category : #'test - building' }
SpToploListAdapterTest >> openListWith: aBlock [
	"Open a list of #a, #b and #c configured by aBlock, in a window where all of them are visible."

	listPresenter := SpListPresenter new items: { #a. #b. #c }.
	aBlock value: listPresenter.
	listPresenter application: application.
	listPresenter asWindow
		initialExtent: 400 @ 300;
		open.
	self waitUntilUIRedrawed
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayBackgroundColor [

	self openListWith: [ :list | list displayBackgroundColor: [ :item | item = #b ifTrue: [ Color yellow ] ] ].
	self assert: (self elementOf: #b) background equals: Color yellow asBlBackground.
	self assert: (self elementOf: #a) background isTransparent
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayBold [

	self openListWith: [ :list | list displayBold: [ :item | item = #b ] ].
	self assertCollection: (self textAttributesOf: #b) includesAll: { BlFontWeightAttribute bold }.
	self denyCollection: (self textAttributesOf: #a) includesAll: { BlFontWeightAttribute bold }
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayColor [

	self openListWith: [ :list | list displayColor: [ :item | item = #b ifTrue: [ Color red ] ] ].
	self assertCollection: (self textAttributesOf: #b) includesAll: { (BlTextForegroundAttribute paint: Color red) }.
	self denyCollection: (self textAttributesOf: #a) includesAll: { (BlTextForegroundAttribute paint: Color red) }
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayItalic [

	self openListWith: [ :list | list displayItalic: [ :item | item = #b ] ].
	self assertCollection: (self textAttributesOf: #b) includesAll: { BlFontEmphasisAttribute italic }.
	self denyCollection: (self textAttributesOf: #a) includesAll: { BlFontEmphasisAttribute italic }
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayUnderlineAndStrikethrough [

	self openListWith: [ :list |
		list
			displayUnderline: [ :item | item ~= #a ];
			displayStrikethrough: [ :item | item = #c ] ].
	self denyCollection: (self textAttributesOf: #a) includesAll: { BlTextDecorationAttribute new underline }.
	self assertCollection: (self textAttributesOf: #b) includesAll: { BlTextDecorationAttribute new underline }.
	self assertCollection: (self textAttributesOf: #c) includesAll: { (BlTextDecorationAttribute new
		 underline;
		 lineThrough;
		 yourself) }
]

{ #category : #tests }
SpToploListAdapterTest >> testProgrammaticSelectionNotifiesOnce [

	| changes |
	self buildListPresenter.
	changes := 0.
	listPresenter whenSelectionChangedDo: [ changes := changes + 1 ].
	listPresenter selectIndex: 2.
	self waitUntilUIRedrawed.
	self assert: listPresenter selectedIndex equals: 2.
	self
		assert: listPresenter adapter widget selecter selectedIndexes
		equals: #( 2 ).
	self assert: changes equals: 1
]

{ #category : #accessing }
SpToploListAdapterTest >> textAttributesOf: anItem [

	^ (self elementOf: anItem) label text attributesAt: 1
]
