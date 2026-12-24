"
I test that the text of a widget gets the size, the weight and the color that the style sheet of its application defines for its styles.
"
Class {
	#name : #SpToploTextStyleTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'label'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploTextStyleTest >> openLabel [

	label open.
	self waitUntilUIRedrawed
]

{ #category : #running }
SpToploTextStyleTest >> setUp [

	super setUp.
	label := (SpLabelPresenter newApplication: application)
		         label: 'Text';
		         yourself
]

{ #category : #helpers }
SpToploTextStyleTest >> shownFontSize [

	^ self shownStyle resolvedFontSize value
]

{ #category : #helpers }
SpToploTextStyleTest >> shownStyle [

	^ self shownStyleOf: label adapter widget text
]

{ #category : #helpers }
SpToploTextStyleTest >> shownStyleOf: aText [
	"Return the font and the color that draw a text"

	| builder |
	builder := BlTextFontAndStyleBuilder new.
	(aText attributesAt: 1) do: [ :attribute | attribute applyOnFontAndStyleBuilder: builder ].
	^ builder
]

{ #category : #tests }
SpToploTextStyleTest >> testDisplayColorWinsOverTheStyle [

	label displayColor: [ Color blue ].
	self openLabel.
	label addStyle: 'headerError'.
	self waitUntilUIRedrawed.
	self assert: self shownStyle color equals: Color blue
]

{ #category : #tests }
SpToploTextStyleTest >> testLinkKeepsItsColorWithoutStyle [

	| urlColor |
	label := (SpLinkPresenter newApplication: application)
		         label: 'Text';
		         yourself.
	self openLabel.
	urlColor := self shownStyle color.
	self assert: urlColor equals: label adapter theme urlColor.

	label addStyle: 'title'.
	self waitUntilUIRedrawed.
	self assert: self shownStyle color equals: urlColor
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleAddedAfterOpen [

	self openLabel.
	label addStyle: 'headerError'.
	self waitUntilUIRedrawed.
	self assert: self shownStyle color equals: Color red
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheColorOfTheText [

	label addStyle: 'headerError'.
	self openLabel.
	self assert: self shownStyle color equals: Color red
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheSizeOfTheText [
	"The title of the default style sheet has 14 points."

	label addStyle: 'title'.
	self openLabel.
	self assert: self shownFontSize equals: (TextStyle pointsToPixels: 14)
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleInAnApplicationWithAnotherConfiguration [
	"The style sheet comes from the configuration, and only SpToploApplicationConfiguration and SpMorphicConfiguration keep one"

	application useBackend: #Toplo with: SpApplicationConfiguration new.
	application backend host: backend host.
	label addStyle: 'title'.
	self openLabel.
	self assert: self shownFontSize equals: (TextStyle pointsToPixels: 14)
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleInsideOfTheStyleOfTheOwner [

	| owner |
	application configuration addStyleSheetFromString: '.application [ .form [ .title [ Draw { #color : #orange } ] ] ]'.
	owner := SpPresenter newApplication: application.
	label := owner newLabel
		         label: 'Text';
		         addStyle: 'title';
		         yourself.
	owner
		addStyle: 'form';
		layout: (SpBoxLayout newTopToBottom
			 add: label;
			 yourself).
	owner open.
	self waitUntilUIRedrawed.
	self assert: self shownStyle color equals: Color orange
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleKeepsTheTokensOfTheApplication [
	"The style gives no color, so it must not touch the one that the application gave to the widget"

	self openLabel.
	label adapter widget addTokenNamed: #'color-text' withValue: Color blue.
	label addStyle: 'title'.
	self waitUntilUIRedrawed.
	self assert: self shownStyle color equals: Color blue.

	label removeStyle: 'title'.
	self waitUntilUIRedrawed.
	self assert: self shownStyle color equals: Color blue
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleOfAButton [

	| button style |
	application configuration addStyleSheetFromString: '.application [ .button [ .danger [ Font { #size : 20, #color : #red } ] ] ]'.
	button := (SpButtonPresenter newApplication: application)
		          label: 'Text';
		          addStyle: 'danger';
		          yourself.
	button open.
	self waitUntilUIRedrawed.
	style := self shownStyleOf: button adapter widget label text.
	self assert: style resolvedFontSize value equals: (TextStyle pointsToPixels: 20).
	self assert: style color equals: Color red
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleOfTheStyleSheetOfTheApplication [

	application configuration addStyleSheetFromString: '.application [ .label [ .warning [ Font { #bold : true }, Draw { #color : #orange } ] ] ]'.
	label addStyle: 'warning'.
	self openLabel.
	self assert: self shownStyle fontWeight equals: BlFontWeight bold.
	self assert: self shownStyle color equals: Color orange
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleRemovedAfterOpen [

	| plainSize |
	self openLabel.
	plainSize := self shownFontSize.
	label addStyle: 'title'.
	self waitUntilUIRedrawed.
	self deny: self shownFontSize equals: plainSize.

	label removeStyle: 'title'.
	self waitUntilUIRedrawed.
	self assert: self shownFontSize equals: plainSize
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleSheetCanStyleAllTheLabels [

	application configuration addStyleSheetFromString: '.application [ .label [ Font { #size : 20 } ] ]'.
	self openLabel.
	self assert: self shownFontSize equals: (TextStyle pointsToPixels: 20)
]

{ #category : #tests }
SpToploTextStyleTest >> testTheLastStyleWins [

	label
		addStyle: 'title';
		addStyle: 'subtitle'.
	self openLabel.
	self assert: self shownFontSize equals: (TextStyle pointsToPixels: 12)
]
