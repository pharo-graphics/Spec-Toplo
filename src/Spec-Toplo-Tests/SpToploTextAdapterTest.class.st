Class {
	#name : #SpToploTextAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'textPresenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploTextAdapterTest >> buildTextPresenter [

	textPresenter := SpTextPresenter new.
	textPresenter application: application.
	textPresenter text: 'abc' , String cr , 'de'.
	textPresenter build
]

{ #category : #tests }
SpToploTextAdapterTest >> testContextMenuCopiesTheSelection [

	self buildTextPresenter.
	textPresenter open.
	self waitUntilUIRedrawed.
	textPresenter
		selectionInterval: (2 to: 3);
		showContextMenu.
	self waitUntilUIRedrawed.
	textPresenter adapter widget currentContextMenu items first eventSimulator click.
	self waitUntilUIRedrawed.
	self assert: Clipboard clipboardText asString equals: 'bc'
]

{ #category : #tests }
SpToploTextAdapterTest >> testContextMenuOfAText [

	self buildTextPresenter.
	textPresenter actionsWith: [ :group | group addActionWith: [ :action | action name: 'Translate' ] ].
	self assert: (self menuEntriesOf: textPresenter) equals: #( #( 'Translate' ) #( 'Copy' 'Cut' 'Paste' 'Paste...' ) )
]

{ #category : #tests }
SpToploTextAdapterTest >> testContextMenuOfATextThatIsNotEditable [

	self buildTextPresenter.
	textPresenter beNotEditable.
	self assert: (self menuEntriesOf: textPresenter) equals: #( #( 'Copy' ) )
]

{ #category : #tests }
SpToploTextAdapterTest >> testContextMenuOfTheApplicationReplacesTheEditionMenu [

	self buildTextPresenter.
	textPresenter contextMenu: [
		textPresenter newMenu
			addItem: [ :item | item name: 'Translate' ];
			yourself ].
	self assert: (self menuEntriesOf: textPresenter) equals: #( #( 'Translate' ) )
]

{ #category : #tests }
SpToploTextAdapterTest >> testCopyCutAndPaste [

	self buildTextPresenter.
	textPresenter selectionInterval: (1 to: 2).
	textPresenter doTextCopy.
	self assert: Clipboard clipboardText asString equals: 'ab'.

	textPresenter selectionInterval: (2 to: 3).
	textPresenter doTextCut.
	self assert: Clipboard clipboardText asString equals: 'bc'.
	self assert: textPresenter text asString equals: 'a' , String cr , 'de'.

	textPresenter cursorPositionIndex: 1.
	textPresenter doTextPaste.
	self assert: textPresenter text asString equals: 'bca' , String cr , 'de'
]

{ #category : #tests }
SpToploTextAdapterTest >> testCopyWithoutSelectionCopiesTheLineOfTheCursor [

	self buildTextPresenter.
	textPresenter cursorPositionIndex: 5.
	textPresenter doTextCopy.
	self assert: Clipboard clipboardText asString equals: 'de'
]

{ #category : #tests }
SpToploTextAdapterTest >> testCursorPosition [

	self buildTextPresenter.

	textPresenter cursorPositionIndex: 4.
	self assert: textPresenter cursorPosition equals: 4 @ 1.

	textPresenter cursorPositionIndex: 5.
	self assert: textPresenter cursorPosition equals: 1 @ 2
]

{ #category : #tests }
SpToploTextAdapterTest >> testCutAndPasteDoNotChangeATextThatIsNotEditable [

	self buildTextPresenter.
	textPresenter
		beNotEditable;
		selectionInterval: (1 to: 2);
		doTextCopy;
		doTextCut;
		doTextPaste.
	self assert: textPresenter text asString equals: 'abc' , String cr , 'de'
]

{ #category : #tests }
SpToploTextAdapterTest >> testNotBeingPasswordKeepsTheUndoOfAField [

	| field |
	field := SpTextInputFieldPresenter newApplication: application.
	field
		text: 'abc';
		open.
	field adapter type: 'd'.
	self waitUntilUIRedrawed.

	field bePassword: false.
	field adapter widget editor undo.
	self assert: field text equals: 'abc'
]

{ #category : #tests }
SpToploTextAdapterTest >> testOpeningDoesNotChangeTheText [

	| text numberOfChanges |
	numberOfChanges := 0.
	text := SpTextPresenter newApplication: application.
	text
		text: 'Some text';
		whenTextChangedDo: [ numberOfChanges := numberOfChanges + 1 ].
	text open.
	self waitUntilUIRedrawed.
	self assert: numberOfChanges equals: 0.

	text adapter type: 'More'.
	self waitUntilUIRedrawed.
	self assert: numberOfChanges equals: 1
]

{ #category : #tests }
SpToploTextAdapterTest >> testPasswordSetBeforeTheOpeningIsHidden [

	| field |
	field := SpTextInputFieldPresenter newApplication: application.
	field
		text: 'abc';
		bePassword;
		open.
	self assert: field adapter widget text asString equals: '***'.
	self assert: field text equals: 'abc'
]

{ #category : #tests }
SpToploTextAdapterTest >> testPasswordWithStylesIsHidden [

	| field |
	field := SpTextInputFieldPresenter newApplication: application.
	field
		bePassword;
		open.
	field text: 'secret' asText.
	self assert: field adapter widget text asString equals: '******'.
	self assert: field text asString equals: 'secret'
]

{ #category : #tests }
SpToploTextAdapterTest >> testPlainTextDoesNotTakeTheStyleOfTheFormerText [

	{
		SpTextPresenter.
		SpTextInputFieldPresenter } do: [ :presenterClass |
			| presenter widget attributesOfTheTheme |
			presenter := presenterClass newApplication: application.
			presenter
				text: 'abc';
				open.
			self waitUntilUIRedrawed.
			widget := presenter adapter widget.
			attributesOfTheTheme := (widget text attributesAt: 1) asSet.

			presenter text: 'bold' asText allBold.
			self assert: ((widget text attributesAt: 1) includes: BlFontWeightAttribute bold).

			presenter text: 'xyz'.
			self waitUntilUIRedrawed.
			self assert: (widget text attributesAt: 1) asSet equals: attributesOfTheTheme ]
]

{ #category : #tests }
SpToploTextAdapterTest >> testPlainTextReplacesAStyledTextWithTheSameCharacters [

	| isBold |
	self buildTextPresenter.
	isBold := [ (textPresenter adapter widget text attributesAt: 1) anySatisfy: [ :attribute | attribute = BlFontWeightAttribute bold ] ].
	textPresenter text: ('abc' asText
		 addAttribute: TextEmphasis bold;
		 yourself).
	self assert: isBold value.

	textPresenter text: 'abc'.
	self deny: isBold value
]

{ #category : #tests }
SpToploTextAdapterTest >> testSelectAndPasteARecentText [

	| olderText |
	#( 'older' 'newer' ) do: [ :text | Clipboard clipboardText: text ].
	olderText := Clipboard recentClippings second asString.
	self buildTextPresenter.
	textPresenter selectAll.
	SpWindowSimulateOpenModal
		value: [ :window |
			window presenter selectIndex: 2.
			window presenter accept ]
		during: [ textPresenter doTextSelectAndPaste ].
	self assert: textPresenter text asString equals: olderText
]

{ #category : #tests }
SpToploTextAdapterTest >> testSettingThePasswordOfAField [

	| field |
	field := SpTextInputFieldPresenter newApplication: application.
	field
		bePassword;
		open.
	field adapter type: 'abc'.
	self waitUntilUIRedrawed.

	field text: 'abc' copy.
	self assert: field adapter widget text asString equals: '***'.

	"The password is now what the widget already shows."
	field text: '***'.
	self assert: field adapter getText equals: '***'
]

{ #category : #tests }
SpToploTextAdapterTest >> testSettingTheSameTextIsNotAChange [

	{
		SpTextPresenter.
		SpTextInputFieldPresenter } do: [ :presenterClass |
			| presenter |
			presenter := presenterClass newApplication: application.
			presenter
				text: 'ab';
				open.
			presenter adapter type: 'x'.
			self waitUntilUIRedrawed.

			presenter text: 'xab' copy.
			presenter adapter widget editor undo.
			self assert: presenter text equals: 'ab' ]
]

{ #category : #tests }
SpToploTextAdapterTest >> testSettingTheTextOfAFieldKeepsTheFormerChanges [

	| field editor |
	field := SpTextInputFieldPresenter newApplication: application.
	field
		text: 'ab';
		open.
	field adapter type: 'x'.
	self waitUntilUIRedrawed.
	field text: 'other'.
	editor := field adapter widget editor.

	editor undo.
	self assert: field text equals: 'xab'.

	editor undo.
	self assert: field text equals: 'ab'
]

{ #category : #tests }
SpToploTextAdapterTest >> testTextThatDoesNotExpandCanBeRead [

	| presenter |
	presenter := SpPresenter newApplication: application.
	textPresenter := presenter newText
		                 text: 'Some text';
		                 yourself.
	presenter layout: (SpGridLayout new
		 add: textPresenter atPoint: 1 @ 1;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.

	self assert: textPresenter adapter widget height equals: 40
]

{ #category : #tests }
SpToploTextAdapterTest >> testTextWithAnHeightKeepsIt [

	| presenter |
	presenter := SpPresenter newApplication: application.
	textPresenter := presenter newText
		                 text: 'Some text';
		                 yourself.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: textPresenter height: 20;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.

	self assert: textPresenter adapter widget height equals: 20
]

{ #category : #tests }
SpToploTextAdapterTest >> testTypingAfterAPlainTextDoesNotTakeTheStyleOfTheFormerText [

	{
		SpTextPresenter.
		SpTextInputFieldPresenter } do: [ :presenterClass |
			| presenter widget |
			presenter := presenterClass newApplication: application.
			presenter
				text: 'bold' asText allBold;
				open.
			presenter text: 'xyz'.
			self waitUntilUIRedrawed.

			widget := presenter adapter widget.
			widget deleter
				from: 0 to: 3;
				delete.
			presenter adapter type: 'typed'.
			self waitUntilUIRedrawed.
			self assert: widget text asString equals: 'typed'.
			self deny: ((widget text attributesAt: 1) includes: BlFontWeightAttribute bold) ]
]

{ #category : #tests }
SpToploTextAdapterTest >> testUndoAStyledTextSetByTheProgram [

	| styledText |
	self buildTextPresenter.
	styledText := 'new text' asText allBold.
	textPresenter text: styledText.
	self assert: textPresenter text identicalTo: styledText.

	textPresenter adapter widget editor undo.
	self assert: textPresenter text equals: 'abc' , String cr , 'de'
]

{ #category : #tests }
SpToploTextAdapterTest >> testUndoAndRedoATextSetByTheProgram [

	| editor |
	self buildTextPresenter.
	editor := textPresenter adapter widget editor.
	editor undo.
	self assert: textPresenter text equals: 'abc' , String cr , 'de'.

	textPresenter text: 'new text'.
	editor undo.
	self assert: textPresenter text equals: 'abc' , String cr , 'de'.

	editor redo.
	self assert: textPresenter text equals: 'new text'
]

{ #category : #tests }
SpToploTextAdapterTest >> testUndoKeepsThePasswordOfAField [

	| field |
	field := SpTextInputFieldPresenter newApplication: application.
	field
		bePassword;
		open.
	field adapter type: 'abc'.
	self waitUntilUIRedrawed.
	field text: 'secret'.

	2 timesRepeat: [ field adapter widget editor undo ].
	self assert: field text equals: 'secret'.

	field bePassword: false.
	field text: 'visible'.
	field adapter widget editor undo.
	self assert: field text equals: 'secret'
]
