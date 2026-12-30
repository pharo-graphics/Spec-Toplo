Class {
	#name : #SpToploBackendForTest,
	#superclass : #SpAbstractBackendForTest,
	#instVars : [
		'app',
		'host',
		'initialSpaces'
	],
	#category : #'Spec-Toplo-Tests-Backend'
}

{ #category : #accessing }
SpToploBackendForTest class >> availableBackendsForTest [

	^ BlParameterizedHostTest availableHosts collect: [ :each | self host: each ]
]

{ #category : #'instance creation' }
SpToploBackendForTest class >> host: aHost [

	^ self new
		host: aHost;
		yourself
]

{ #category : #accessing }
SpToploBackendForTest >> app [

	^ app
]

{ #category : #asserting }
SpToploBackendForTest >> assertHasHeader: anAdapter [

	self waitUntilUIRedrawed.
	self assert: anAdapter hasHeader
]

{ #category : #asserting }
SpToploBackendForTest >> assertIcon: aForm equals: anotherForm [

	self assert: anotherForm = aForm
]

{ #category : #asserting }
SpToploBackendForTest >> assertImage: actual equals: expected [

	(expected isNil and: [ actual isNil or: [
			actual width = 1 and: [ actual height = 1 ] ] ])
		ifTrue: [ ^ self ].

	self assert: actual width = expected width.
	self assert: actual height = expected height.
	self assert: actual bits = expected bits
]

{ #category : #asserting }
SpToploBackendForTest >> assertList: anAdapter displayItems: aCollection [
	"Only the visible rows are compared, so the list must be high enough to show all the items."

	| shownItems |
	self waitUntilUIRedrawed.
	shownItems := anAdapter searchListElement nodes collect: [ :node | (self textsIn: node) first ] as: Array.
	self assert: shownItems = aCollection asArray
]

{ #category : #asserting }
SpToploBackendForTest >> assertListHeaderOf: aSpToploListAdapter equals: aCollection [

	self waitUntilUIRedrawed.
	self assert: { aSpToploListAdapter headerLabel text asString } = aCollection asArray
]

{ #category : #accessing }
SpToploBackendForTest >> boundsOf: anAdapter [
	"The bounds of an element are in its window, so the position of the window is added to compare them with those of the window."

	^ anAdapter widgetElement boundsInSpace asRectangle translateBy: anAdapter widgetSpace position
]

{ #category : #simulating }
SpToploBackendForTest >> clickFirstRowAndColumn: aSpToploListAdapter [

	self waitUntilUIRedrawed.
	(self firstRowNodeOf: aSpToploListAdapter) eventSimulator click
]

{ #category : #running }
SpToploBackendForTest >> closeAllWindows [
	"Delete every window opened by the test, ensure any newly opened space is closed, and wait for the host to settle."

	[ app windows copy do: [ :each | each delete ] ] ensure: [
		self host spaces reject: [ :each | initialSpaces includes: each ] thenDo: [ :each | each close ].
		self host isRunning ifTrue: [ self host settle ] ]
]

{ #category : #accessing }
SpToploBackendForTest >> colorOfCodeStyle: aSymbol [
	"A style without a color keeps the one of the default style."

	| text |
	text := 'code' asRopedText.
	{
		#default.
		aSymbol } do: [ :name | (BlSHRBTextStyler initialTextAttributes at: name) do: [ :attribute | attribute applyToBlText: text ] ].
	^ self colorOfTextWith: (text attributesAt: 1)
]

{ #category : #accessing }
SpToploBackendForTest >> colorOfText: anAdapter at: anIndex [

	^ self colorOfTextWith: (anAdapter widget text attributesAt: anIndex)
]

{ #category : #accessing }
SpToploBackendForTest >> colorOfTextWith: attributes [
	"Return the color that draws a text with these attributes, whichever attribute gives it"

	^ (self fontAndStyleOfTextWith: attributes) color
]

{ #category : #accessing }
SpToploBackendForTest >> colorShownByLabel: anAdapter [

	^ (self fontAndStyleOfLabel: anAdapter) color
]

{ #category : #accessing }
SpToploBackendForTest >> columnTitlesOf: anAdapter [

	^ anAdapter columns collect: [ :column | column title ] as: Array
]

{ #category : #asserting }
SpToploBackendForTest >> denyHasHeader: aSpToploListAdapter [

	self waitUntilUIRedrawed.
	self assert: aSpToploListAdapter isShowColumnHeaders not
]

{ #category : #simulating }
SpToploBackendForTest >> doubleClickFirstRowAndColumn: aSpToploListAdapter [

	self waitUntilUIRedrawed.
	(self firstRowNodeOf: aSpToploListAdapter) eventSimulator doubleClick
]

{ #category : #accessing }
SpToploBackendForTest >> extentShownByImage: anAdapter [

	^ anAdapter widget innerImage imageBounds extent
]

{ #category : #simulating }
SpToploBackendForTest >> firstRowNodeOf: aSpToploListAdapter [
	"Answer the node of the first row of the adapted list or table."

	^ aSpToploListAdapter firstRowNode
]

{ #category : #private }
SpToploBackendForTest >> fontAndStyleOfLabel: anAdapter [
	"Answer the font and the color that draw the beginning of the text."

	^ self fontAndStyleOfTextWith: ((self textElementsOfLabel: anAdapter) first text attributesAt: 1)
]

{ #category : #private }
SpToploBackendForTest >> fontAndStyleOfTextWith: attributes [

	| builder |
	builder := BlTextFontAndStyleBuilder new.
	attributes do: [ :attribute | attribute applyOnFontAndStyleBuilder: builder ].
	^ builder
]

{ #category : #accessing }
SpToploBackendForTest >> fontFamilyShownByLabel: anAdapter [
	"A font keeps the name that was asked, even when Bloc does not have this font: the face is the one that draws."

	^ (self fontAndStyleOfLabel: anAdapter) font asAeFTFace familyName
]

{ #category : #accessing }
SpToploBackendForTest >> fontSizeShownByLabel: anAdapter [

	^ (self fontAndStyleOfLabel: anAdapter) resolvedFontSize value
]

{ #category : #accessing }
SpToploBackendForTest >> host [

	^ host ifNil: [ host := BlHeadlessHost default ]
]

{ #category : #accessing }
SpToploBackendForTest >> host: aHost [

	host := aHost
]

{ #category : #accessing }
SpToploBackendForTest >> linesShownByLabel: anAdapter [

	| elementsByLine |
	elementsByLine := (self textElementsOfLabel: anAdapter) groupedBy: [ :element | element boundsInSpace top ].
	^ elementsByLine values collect: [ :elements | '' join: (elements collect: [ :element | element text asString ]) ]
]

{ #category : #accessing }
SpToploBackendForTest >> numberOfRedoableChangesOf: anAdapter [

	^ (anAdapter widget editor history instVarNamed: #redoCommands) size
]

{ #category : #accessing }
SpToploBackendForTest >> numberOfUndoableChangesOf: anAdapter [

	^ (anAdapter widget editor history instVarNamed: #undoCommands) size
]

{ #category : #opening }
SpToploBackendForTest >> openInstanceOf: aTest [

	aTest window ifNil: [ 
		aTest presenter application: app.
		aTest window: aTest presenter open ].

	self waitUntilUIRedrawed
]

{ #category : #printing }
SpToploBackendForTest >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self host label;
		nextPut: $)
]

{ #category : #running }
SpToploBackendForTest >> runBelowPulseLoopPriority: aBlock [
	"Spec2 generic tests (such as SpAbstractAdapterTest subclasses) do not call settle or waitUntilUIRedrawed between mutations and assertions.
	Run the test just below the pulse loop priority so that the pulse loop preempts the test runner immediately whenever a pulse is requested.
	Native Spec-Toplo tests should still rely on #waitUntilUIRedrawed for multi-frame settlement."

	| process previousPriority |
	process := Processor activeProcess.
	previousPriority := process priority.
	process priority: (previousPriority min: self host pulseLoop processPriority - 1).
	^ aBlock ensure: [ process priority: previousPriority ]
]

{ #category : #running }
SpToploBackendForTest >> runTest: aBlock [

	initialSpaces := self host spaces copy.

	self runBelowPulseLoopPriority: [ [
		app := SpApplication new.
		app useBackend: #Toplo.
		app backend host: self host.
		app propertyAt: #testBackend put: self.
		aBlock value
		] ensure: [ self closeAllWindows ] ]
]

{ #category : #running }
SpToploBackendForTest >> runTestWithApplication: aBlock [

	self runTest: [ aBlock value: app ]
]

{ #category : #accessing }
SpToploBackendForTest >> stylesInFirstRowOf: anAdapter [

	| labels |
	labels := anAdapter firstRowNode allChildrenBreadthFirstSelect: [ :each | each isKindOf: ToLabel ].
	^ self stylesOf: labels first text
]

{ #category : #private }
SpToploBackendForTest >> stylesOf: aText [

	| attributes styles |
	attributes := aText attributesAt: 1.
	styles := Set new.
	(attributes includes: BlFontWeightAttribute bold) ifTrue: [ styles add: #bold ].
	(attributes includes: BlFontEmphasisAttribute italic) ifTrue: [ styles add: #italic ].
	attributes
		select: [ :each | each isKindOf: BlTextDecorationAttribute ]
		thenDo: [ :each |
			each decoration type typesDo: [ :type |
				type = BlTextDecorationType underline ifTrue: [ styles add: #underline ].
				type = BlTextDecorationType lineThrough ifTrue: [ styles add: #strikethrough ] ] ].
	^ styles
]

{ #category : #accessing }
SpToploBackendForTest >> stylesShownByLabel: anAdapter [

	^ self stylesOf: (self textElementsOfLabel: anAdapter) first text
]

{ #category : #accessing }
SpToploBackendForTest >> textBottomShownByLabel: anAdapter [

	^ ((self textElementsOfLabel: anAdapter) max: [ :element | element boundsInSpace bottom ]) + anAdapter widgetSpace position y
]

{ #category : #private }
SpToploBackendForTest >> textElementsOfLabel: anAdapter [
	"A wrapping label has a text element for each word, with its own look."

	^ anAdapter widget allChildrenBreadthFirstSelect: [ :element | element isTextElement ]
]

{ #category : #accessing }
SpToploBackendForTest >> textShownByLabel: anAdapter [
	"An element whose text is ellipsized draws another text than its own"

	^ '' join: ((self textElementsOfLabel: anAdapter) collect: [ :element | element paragraph text asString ])
]

{ #category : #private }
SpToploBackendForTest >> textsIn: anElement [
	"Answer the texts that we see in anElement, from left to right."

	| textElements |
	textElements := anElement allChildrenBreadthFirstSelect: [ :element | element isTextElement ].
	^ (textElements asArray sorted: [ :element | element boundsInSpace left ] ascending) collect: [ :element | element paragraph text asString ]
]

{ #category : #accessing }
SpToploBackendForTest >> textsInFirstRowOf: anAdapter [

	^ self textsIn: anAdapter firstRowNode
]

{ #category : #testing }
SpToploBackendForTest >> waitUntilUIRedrawed [
	"Wait until the space of every open window is settled."

	app ifNil: [ ^ self ].

	(app windows
		select: [ :each | each hasAdapter ]
		thenCollect: [ :each | each adapter widgetSpace ])
		do: [ :each | each settle ]
]
