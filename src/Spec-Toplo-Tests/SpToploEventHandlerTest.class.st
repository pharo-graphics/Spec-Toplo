"
I check that the handlers of a presenter (see `SpEventHandler`) receive the events that the user makes on its widget, and that the widget still reacts to them.

## Variables

### Instance variables

- **owner** (`SpPresenter`): contains the presenter under test.
- **received** (`OrderedCollection`): what the handlers and the actions of the widgets added, in the order of the events.
"
Class {
	#name : #SpToploEventHandlerTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'owner',
		'received'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploEventHandlerTest >> clickOn: aPresenter [

	aPresenter adapter widget eventSimulator click
]

{ #category : #helpers }
SpToploEventHandlerTest >> open: aPresenter [

	owner layout: (SpBoxLayout newTopToBottom
		 add: aPresenter expand: false;
		 yourself).
	owner open.
	self waitUntilUIRedrawed
]

{ #category : #running }
SpToploEventHandlerTest >> setUp [

	super setUp.
	received := OrderedCollection new.
	owner := SpPresenter newApplication: application
]

{ #category : #tests }
SpToploEventHandlerTest >> testClickOnAButtonWithHandlers [

	| button |
	button := owner newButton
		          action: [ received add: #action ];
		          yourself.
	button eventHandler
		whenMouseDownDo: [ received add: #down ];
		whenMouseUpDo: [ received add: #up ].
	self open: button.
	self clickOn: button.
	self assert: received asArray equals: #( down up action )
]

{ #category : #tests }
SpToploEventHandlerTest >> testClickOnACheckBoxInARowThatReactsToTheMouse [

	| checkBox |
	checkBox := owner newCheckBox.
	owner eventHandler whenMouseDownDo: [ checkBox toggleState ].
	self open: checkBox.
	self clickOn: checkBox.
	self assert: checkBox state
]

{ #category : #tests }
SpToploEventHandlerTest >> testClickOnADisabledButtonDoesNotTakeTheFocus [

	| input button |
	input := owner newTextInput.
	button := owner newButton
		          enabled: false;
		          yourself.
	owner layout: (SpBoxLayout newTopToBottom
		 add: input;
		 add: button;
		 yourself).
	owner open.
	self waitUntilUIRedrawed.
	input takeKeyboardFocus.
	self clickOn: button.
	self assert: input hasKeyboardFocus
]

{ #category : #tests }
SpToploEventHandlerTest >> testClickOnALinkDoesNotTakeTheFocus [

	| input link |
	input := owner newTextInput.
	link := owner newLink
		        label: 'Pharo';
		        action: [ received add: #action ];
		        yourself.
	owner layout: (SpBoxLayout newTopToBottom
		 add: input expand: false;
		 add: link expand: false;
		 yourself).
	owner open.
	self waitUntilUIRedrawed.
	input takeKeyboardFocus.
	self clickOn: link.
	self assert: received asArray equals: #( action ).
	self assert: input hasKeyboardFocus
]

{ #category : #tests }
SpToploEventHandlerTest >> testClickOnARowGivesTheFocusToATable [

	| table |
	table := owner newTable
		         addColumn: (SpStringTableColumn title: 'Name' evaluated: #asString);
		         items: #( 1 2 );
		         yourself.
	table eventHandler
		whenMouseDownDo: [ received add: #down ];
		whenFocusReceivedDo: [ received add: #focusReceived ].
	owner layout: (SpBoxLayout newTopToBottom
		 add: table;
		 yourself).
	owner open.
	self waitUntilUIRedrawed.
	table adapter firstRowNode eventSimulator click.
	self assert: received asArray equals: #( down focusReceived )
]

{ #category : #tests }
SpToploEventHandlerTest >> testClickOnTheBorderOfATextInputWithAHandlerGivesItTheFocus [

	| input |
	input := owner newTextInput.
	input eventHandler whenMouseDownDo: [ received add: #down ].
	self open: input.
	input adapter widget eventSimulator clickAt: input adapter widget boundsInSpace asRectangle leftCenter + (1 @ 0).
	self assert: received asArray equals: #( down ).
	self assert: input adapter widget isFocused
]

{ #category : #tests }
SpToploEventHandlerTest >> testClickTakesTheFocusBeforeTheAction [

	| input button checkBox radioButton |
	input := owner newTextInput.
	button := owner newButton.
	checkBox := owner newCheckBox.
	radioButton := owner newRadioButton.
	owner newRadioButton associatedRadioButtons: { radioButton }.
	input eventHandler whenFocusLostDo: [ received add: #focusLost ].
	button action: [ received add: #action ].
	checkBox whenActivatedDo: [ received add: #action ].
	radioButton whenActivatedDo: [ received add: #action ].
	owner layout: (SpBoxLayout newTopToBottom
		 add: input;
		 add: button;
		 add: checkBox;
		 add: radioButton;
		 yourself).
	owner open.
	self waitUntilUIRedrawed.
	{
		button.
		checkBox.
		radioButton } do: [ :presenter |
			received removeAll.
			input takeKeyboardFocus.
			self clickOn: presenter.
			self assert: received asArray equals: #( focusLost action ).
			self assert: presenter hasKeyboardFocus ]
]

{ #category : #tests }
SpToploEventHandlerTest >> testFocusAndKeyHandlers [

	| button |
	button := owner newButton.
	button eventHandler
		whenFocusReceivedDo: [ received add: #focusReceived ];
		whenKeyDownDo: [ received add: #keyDown ];
		whenKeyUpDo: [ received add: #keyUp ];
		whenFocusLostDo: [ received add: #focusLost ].
	self open: button.
	button takeKeyboardFocus.
	button adapter widget eventSimulator keyPress: KeyboardKey A.
	button adapter widget loseFocus.
	self assert: received asArray equals: #( focusReceived keyDown keyUp focusLost )
]

{ #category : #tests }
SpToploEventHandlerTest >> testHandlersAddedToAnOpenPresenter [

	| label |
	label := owner newLabel
		         label: 'Text';
		         yourself.
	self open: label.
	label eventHandler
		whenMouseDownDo: [ received add: #first ];
		whenMouseDownDo: [ received add: #second ].
	self clickOn: label.
	self assert: received asArray sorted equals: #( first second )
]

{ #category : #tests }
SpToploEventHandlerTest >> testHandlersAfterMovingThePresenterToAnotherLayout [

	| label firstLayout secondLayout firstAdapter |
	label := owner newLabel
		         label: 'Text';
		         yourself.
	label eventHandler whenMouseDownDo: [ received add: #down ].
	firstLayout := SpBoxLayout newTopToBottom
		               add: label;
		               yourself.
	secondLayout := SpBoxLayout newTopToBottom.
	owner layout: (SpBoxLayout newTopToBottom
		 add: firstLayout;
		 add: secondLayout;
		 yourself).
	owner open.
	firstAdapter := label adapter.
	firstLayout remove: label.
	secondLayout add: label.
	self waitUntilUIRedrawed.
	self clickOn: label.
	self assert: received asArray equals: #( down ).
	self assertEmpty: firstAdapter widgetEventHandlers
]

{ #category : #tests }
SpToploEventHandlerTest >> testHandlersAfterSettingTheLayoutAgain [

	| label |
	label := owner newLabel
		         label: 'Text';
		         yourself.
	label eventHandler whenMouseEnterDo: [ received add: #label ].
	owner eventHandler whenMouseEnterDo: [ received add: #owner ].
	self open: label.
	owner window rebuildWithSpecLayout: (SpBoxLayout newLeftToRight
		 add: label;
		 yourself).
	self waitUntilUIRedrawed.
	label adapter widget eventSimulator mouseMoveInside.
	self assert: received asArray equals: #( label owner )
]

{ #category : #tests }
SpToploEventHandlerTest >> testHandlersRunOnceInNestedLayouts [

	| presenter |
	presenter := owner newPresenter.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: (SpBoxLayout newLeftToRight
			  add: (presenter newLabel
				   label: 'Text';
				   yourself);
			  yourself);
		 yourself).
	presenter eventHandler
		whenMouseEnterDo: [ received add: #enter ];
		whenMouseDownDo: [ received add: #down ].
	self open: presenter.
	presenter adapter widget eventSimulator
		mouseMoveInside;
		click.
	self assert: received asArray equals: #( enter down )
]

{ #category : #tests }
SpToploEventHandlerTest >> testKeyCharacterIsTheOneOfMorphic [

	{
		(KeyboardKey A -> $a).
		(KeyboardKey one -> $1).
		(KeyboardKey period -> $.).
		(KeyboardKey space -> Character space).
		(KeyboardKey enter -> Character cr).
		(KeyboardKey down -> Character arrowDown).
		(KeyboardKey F1 -> Character null).
		(KeyboardKey shiftLeft -> Character null) } do: [ :association |
			self
				assert: (BlKeyDownEvent new
					 key: association key;
					 yourself) keyCharacter
				equals: association value ]
]

{ #category : #tests }
SpToploEventHandlerTest >> testKeyValueIsTheCodeOfTheCharacter [

	self
		assert: (BlKeyDownEvent new
			 key: KeyboardKey down;
			 yourself) keyValue
		equals: Character arrowDown asInteger
]

{ #category : #tests }
SpToploEventHandlerTest >> testMouseHandlers [

	| label |
	label := owner newLabel
		         label: 'Text';
		         yourself.
	label eventHandler
		whenMouseEnterDo: [ received add: #enter ];
		whenMouseMoveDo: [ received add: #move ];
		whenMouseDownDo: [ received add: #down ];
		whenMouseUpDo: [ received add: #up ];
		whenDoubleClickDo: [ received add: #doubleClick ];
		whenMouseLeaveDo: [ received add: #leave ].
	self open: label.
	label adapter widget eventSimulator
		mouseMoveInside;
		doubleClick;
		mouseMoveOutside.
	self assert: received asArray equals: #( enter move down up down up doubleClick leave )
]

{ #category : #tests }
SpToploEventHandlerTest >> testOwnerDoesNotReceiveAClickOnAButton [

	owner layout: SpBoxLayout newTopToBottom.
	{
		owner newButton.
		owner newCheckBox.
		owner newRadioButton.
		owner newToggleButton.
		(owner instantiate: SpToolbarButtonPresenter) } do: [ :button | owner layout add: button expand: false ].
	owner eventHandler
		whenMouseDownDo: [ received add: #down ];
		whenMouseUpDo: [ received add: #up ];
		whenDoubleClickDo: [ received add: #doubleClick ].
	owner asWindow
		initialExtent: 200 @ 300;
		open.
	self waitUntilUIRedrawed.
	owner layout children do: [ :button | button adapter widget eventSimulator doubleClick ].
	self assertEmpty: received
]

{ #category : #tests }
SpToploEventHandlerTest >> testOwnerDoesNotReceiveAHandledEvent [

	| label |
	label := owner newLabel
		         label: 'Text';
		         yourself.
	label eventHandler
		whenMouseDownDo: [ received add: #down ];
		whenMouseUpDo: [ received add: #up ].
	owner eventHandler
		whenMouseDownDo: [ received add: #downOfOwner ];
		whenMouseUpDo: [ received add: #upOfOwner ].
	self open: label.
	self clickOn: label.
	self assert: received asArray equals: #( down up )
]

{ #category : #tests }
SpToploEventHandlerTest >> testOwnerDoesNotReceiveAnEventWhoseHandlerMovesTheFocus [
	"The handler causes other handled events on the same widget"

	| button input |
	input := owner newTextInput.
	button := owner newButton.
	button eventHandler
		whenKeyDownDo: [ input takeKeyboardFocus ];
		whenFocusLostDo: [ received add: #focusLost ].
	owner eventHandler whenKeyDownDo: [ received add: #keyDownOfOwner ].
	owner layout: (SpBoxLayout newTopToBottom
		 add: button;
		 add: input;
		 yourself).
	owner open.
	self waitUntilUIRedrawed.
	button takeKeyboardFocus.
	button adapter widget eventSimulator keyPress: KeyboardKey A.
	self assert: received asArray equals: #( focusLost )
]

{ #category : #tests }
SpToploEventHandlerTest >> testOwnerReceivesAClickOnALabelAndOnAnImage [

	owner layout: (SpBoxLayout newTopToBottom
		 add: owner newLabel;
		 add: owner newImage;
		 yourself).
	owner eventHandler whenMouseDownDo: [ received add: #down ].
	owner open.
	self waitUntilUIRedrawed.
	owner layout children do: [ :presenter | self clickOn: presenter ].
	self assert: received asArray equals: #( down down )
]

{ #category : #tests }
SpToploEventHandlerTest >> testOwnerReceivesAnEventGivenBack [
	"One of the handlers is enough to give the event back, whatever their order"

	| label |
	label := owner newLabel
		         label: 'Text';
		         yourself.
	label eventHandler
		whenMouseDownDo: [ ];
		whenMouseDownDo: [ :event | event wasHandled: false ];
		whenMouseDownDo: [ ].
	owner eventHandler whenMouseDownDo: [ received add: #downOfOwner ].
	self open: label.
	self clickOn: label.
	self assert: received asArray equals: #( downOfOwner )
]

{ #category : #tests }
SpToploEventHandlerTest >> testPrimaryButton [

	self assert: BlMouseDownEvent primary isPrimaryButton.
	self deny: BlMouseDownEvent secondary isPrimaryButton
]

{ #category : #tests }
SpToploEventHandlerTest >> testRemoveAShortcutOfAnOpenPresenter [

	| button |
	button := owner newButton
		          bindKeyCombination: KeyboardKey F2 asKeyCombination toAction: [ received add: #F2 ];
		          bindKeyCombination: KeyboardKey F3 asKeyCombination toAction: [ received add: #F3 ];
		          yourself.
	self open: button.
	button removeKeyCombination: KeyboardKey F2 asKeyCombination.
	button takeKeyboardFocus.
	button adapter widget eventSimulator
		keyPress: KeyboardKey F2;
		keyPress: KeyboardKey F3.
	self assert: received asArray equals: #( F3 )
]

{ #category : #tests }
SpToploEventHandlerTest >> testSearchBoxOfAnEasyListReceivesTheNextLetters [

	| list searchBox simulator |
	list := owner newEasyListView
		        items: #( 'one' 'two' 'west' );
		        enableSearch;
		        yourself.
	owner layout: (SpBoxLayout newTopToBottom
		 add: list;
		 yourself).
	owner open.
	self waitUntilUIRedrawed.
	searchBox := list readSlotNamed: #searchBox.
	simulator := owner adapter widget eventSimulator.
	list takeKeyboardFocus.
	simulator keyPress: KeyboardKey T.
	self waitUntilUIRedrawed.
	simulator textInput: 'w'.
	self assert: searchBox text equals: 'tw'.
	self assert: list selectedItem equals: 'two'.

	simulator keyPress: KeyboardKey enter.
	self waitUntilUIRedrawed.
	self deny: searchBox isVisible.
	self assert: list selectedItem equals: 'two'
]

{ #category : #tests }
SpToploEventHandlerTest >> testShiftIsNotAModifierKey [

	self deny: (BlKeyDownEvent new
		 modifiers: (BlKeyModifiers new
			  shift: true;
			  yourself);
		 yourself) anyModifierKeyPressed.
	self assert: (BlKeyDownEvent new
		 modifiers: (BlKeyModifiers new
			  shift: true;
			  ctrl: true;
			  yourself);
		 yourself) anyModifierKeyPressed
]

{ #category : #tests }
SpToploEventHandlerTest >> testShortcutRunsInsteadOfTheKeyHandlers [

	| button |
	button := owner newButton.
	button addShortcutWith: [ :action |
		action
			shortcutKey: KeyboardKey F1 asKeyCombination;
			action: [ received add: #shortcut ] ].
	button eventHandler whenKeyDownDo: [ received add: #keyDown ].
	self open: button.
	button takeKeyboardFocus.
	button adapter widget eventSimulator
		keyPress: KeyboardKey F1;
		keyPress: KeyboardKey F2.
	self assert: received asArray equals: #( shortcut keyDown )
]

{ #category : #tests }
SpToploEventHandlerTest >> testTakeKeyboardFocus [

	| presenters layout |
	presenters := {
		              (owner newList
			               items: #( 1 2 );
			               yourself).
		              (owner newComponentList
			               items: { owner newLabel };
			               yourself).
		              owner newText.
		              owner newCode.
		              owner newCheckBox.
		              owner newLink }.
	layout := SpBoxLayout newTopToBottom.
	presenters do: [ :presenter | layout add: presenter ].
	owner layout: layout.
	owner open.
	self waitUntilUIRedrawed.
	presenters do: [ :presenter |
		presenter takeKeyboardFocus.
		self assert: presenter hasKeyboardFocus description: presenter className ]
]
