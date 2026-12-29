"
I test that a widget gets the font and the colors that the style sheet of its application defines for its styles.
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
SpToploTextStyleTest >> testDefaultFontOfTheImageLetsTheThemeDecide [
	"The default style sheet gives this font to everything. A theme gives its tokens to the root of a space."

	self openLabel.
	label adapter widgetSpace root addTokenNamed: #'font-name' withValue: AeFontManager defaultCodeFontFamilyName.
	label addStyle: 'title'.
	self waitUntilUIRedrawed.
	self assert: self shownStyle resolvedFontFamilyName equals: AeFontManager defaultCodeFontFamilyName
]

{ #category : #tests }
SpToploTextStyleTest >> testDisplayBackgroundColorWinsOverTheStyle [

	application configuration addStyleSheetFromString: '.application [ .label [ .warning [ Draw { #backgroundColor : #yellow } ] ] ]'.
	label
		displayBackgroundColor: [ Color green ];
		addStyle: 'warning'.
	self openLabel.
	self assert: label adapter backgroundColor equals: Color green
]

{ #category : #tests }
SpToploTextStyleTest >> testDisplayBlocksThatAnswerFalseKeepTheStyle [

	application configuration addStyleSheetFromString: '.application [ .label [ .warning [ Font { #bold : true, #italic : true } ] ] ]'.
	label
		displayBold: [ false ];
		displayItalic: [ false ];
		addStyle: 'warning'.
	self openLabel.
	self assert: self shownStyle fontWeight equals: BlFontWeight bold.
	self assert: self shownStyle fontSlant equals: BlFontSlant italic
]

{ #category : #tests }
SpToploTextStyleTest >> testDisplayBlocksThatAnswerNilLetTheStyleDecide [

	application configuration addStyleSheetFromString: '.application [ .label [ .warning [ Font { #bold : true, #italic : true }, Draw { #color : #red, #backgroundColor : #yellow } ] ] ]'.
	label
		displayColor: [ nil ];
		displayBold: [ nil ];
		displayItalic: [ nil ];
		displayBackgroundColor: [ nil ];
		addStyle: 'warning'.
	self openLabel.
	self assert: self shownStyle color equals: Color red.
	self assert: self shownStyle fontWeight equals: BlFontWeight bold.
	self assert: self shownStyle fontSlant equals: BlFontSlant italic.
	self assert: label adapter backgroundColor equals: Color yellow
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
SpToploTextStyleTest >> testFontThatBlocDoesNotHaveLetsTheThemeDecide [

	application configuration addStyleSheetFromString: '.application [ .label [ .path [ Font { #name : "A font that Bloc does not have" } ] ] ]'.
	label addStyle: 'path'.
	self openLabel.
	self assert: self shownStyle resolvedFontFamilyName equals: AeFontManager defaultFontFamilyName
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
SpToploTextStyleTest >> testNewTextKeepsTheLookGivenByTheApplication [

	label addStyle: 'title'.
	self openLabel.
	label adapter widget
		background: Color yellow;
		addTokenNamed: #'font-size' withValue: 30.
	label label: 'Another text'.
	self waitUntilUIRedrawed.
	self assert: self shownFontSize equals: 30.
	self assert: label adapter backgroundColor equals: Color yellow
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleAddedAfterOpen [

	self openLabel.
	label addStyle: 'headerError'.
	self waitUntilUIRedrawed.
	self assert: self shownStyle color equals: Color red
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheBackgroundOfTheLabel [

	application configuration addStyleSheetFromString: '.application [ .label [ .success [ Draw { #backgroundColor : #green } ] ] ]'.
	label addStyle: 'success'.
	self openLabel.
	self assert: label adapter backgroundColor equals: Color green
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheColorOfTheText [

	label addStyle: 'headerError'.
	self openLabel.
	self assert: self shownStyle color equals: Color red
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheFontFamilyOfTheText [

	application configuration addStyleSheetFromString: '.application [ .label [ .path [ Font { #name : "Source Code Pro" } ] ] ]'.
	label addStyle: 'path'.
	self openLabel.
	self assert: self shownStyle resolvedFontFamilyName equals: 'Source Code Pro'
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheMinimumWidthOfTheLabel [

	application configuration addStyleSheetFromString: '.application [ .label [ .setting [ Geometry { #minWidth : 300, #width : 300 } ] ] ]'.
	label addStyle: 'setting'.
	self openLabel.
	self assert: label adapter widget minWidth equals: 300.
	self assert: label adapter widget maxWidth equals: Float infinity
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheSizeOfTheText [
	"The title of the default style sheet has 14 points."

	label addStyle: 'title'.
	self openLabel.
	self assert: self shownFontSize equals: (TextStyle pointsToPixels: 14)
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheSlantOfTheText [

	application configuration addStyleSheetFromString: '.application [ .label [ .quote [ Font { #italic : true } ] ] ]'.
	label addStyle: 'quote'.
	self openLabel.
	self assert: self shownStyle fontSlant equals: BlFontSlant italic
]

{ #category : #tests }
SpToploTextStyleTest >> testStyleGivesTheWidthOfTheLabel [
	"The style 'fixed' of the default style sheet aligns the fields of a form"

	| owner widthOfTheText |
	owner := SpPresenter newApplication: application.
	owner layout: (SpBoxLayout newLeftToRight
		 add: label expand: false;
		 yourself).
	owner open.
	self waitUntilUIRedrawed.
	widthOfTheText := label adapter widget width.

	label addStyle: 'fixed'.
	self waitUntilUIRedrawed.
	self assert: label adapter widget width equals: 100.

	label removeStyle: 'fixed'.
	self waitUntilUIRedrawed.
	self assert: label adapter widget width equals: widthOfTheText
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
SpToploTextStyleTest >> testStyleRemovedGivesBackTheLookOfTheTheme [

	| attributesOfTheTheme |
	application configuration addStyleSheetFromString:
		'.application [ .label [ .warning [ Font { #name : "Source Code Pro", #bold : true, #italic : true }, Draw { #color : #red, #backgroundColor : #yellow } ] ] ]'.
	self openLabel.
	attributesOfTheTheme := label adapter textAttributes asSet.
	label addStyle: 'warning'.
	self waitUntilUIRedrawed.
	self deny: label adapter textAttributes asSet equals: attributesOfTheTheme.

	label removeStyle: 'warning'.
	self waitUntilUIRedrawed.
	self assert: label adapter textAttributes asSet equals: attributesOfTheTheme.
	self assert: label adapter widget background isTransparent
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
