Class {
	#name : #SpToploAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploAdapterTest >> bind: aKeyboardKey of: aPresenter toAction: aBlock [

	aPresenter actionsWith: [ :group |
		group addShortcutWith: [ :action |
			action
				shortcutKey: aKeyboardKey asKeyCombination;
				action: aBlock ] ]
]

{ #category : #tests }
SpToploAdapterTest >> testAdapterInstallsShortcutsFromActions [

	| presenter group shortcut buffer |
	group := CmCommandGroup new asSpecGroup.
	group register:
		(SpAction new
			name: 'Test';
			shortcutKey: $p meta;
			action: [ ];
			yourself).

	presenter := application instantiate: SpTablePresenter.
	presenter actions: group.
	presenter build.

	buffer := BlKeyboardBuffer new
		          add: (BlKeyDownEvent new key: KeyboardKey metaLeft);
		          add: (BlKeyDownEvent new key: KeyboardKey P);
		          yourself.
	shortcut := presenter adapter widget shortcuts detect: [ :s | s matches: buffer ] ifNone: [ nil ].
	self assert: shortcut isNotNil
]

{ #category : #tests }
SpToploAdapterTest >> testAdapterUnsubscribeRemovesSubscriptions [

	| presenter adapter |
	presenter := application instantiate: SpLabelPresenter.
	presenter build.
	adapter := presenter adapter.
	self denyEmpty: ((presenter observablePropertyNamed: #visible) instVarNamed: 'subscriptions').

	adapter unsubscribe.
	self assert: (((presenter observablePropertyNamed: #visible) instVarNamed: 'subscriptions') noneSatisfy: [ :sub | sub receiver == adapter ])
]

{ #category : #tests }
SpToploAdapterTest >> testAthensAdapterUnsubscribesFromWidget [

	| presenter adapter handler |
	presenter := application instantiate: SpAthensPresenter.
	presenter build.
	adapter := presenter adapter.
	handler := adapter widgetEventHandlers keys first.
	self assert: (adapter widget eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter widget eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testChangeTheActionsOfAnOpenPresenter [
	"After the button, the adapter of each presenter has its own way to add shortcuts or to follow the presenter"

	{
		SpButtonPresenter.
		SpTextPresenter.
		SpTreeTablePresenter.
		SpImagePresenter.
		SpToolbarButtonPresenter.
		SpActionBarPresenter } do: [ :presenterClass |
			| presenter performed |
			performed := OrderedCollection new.
			presenter := presenterClass newApplication: application.
			self bind: KeyboardKey F1 of: presenter toAction: [ performed add: #previous ].
			presenter open.
			self waitUntilUIRedrawed.
			self bind: KeyboardKey F2 of: presenter toAction: [ performed add: #new ].
			presenter adapter widget requestFocus.
			presenter adapter widget eventSimulator
				keyPress: KeyboardKey F1;
				keyPress: KeyboardKey F2.
			self assert: performed asArray equals: #( new ) ]
]

{ #category : #tests }
SpToploAdapterTest >> testCheckBoxAdapterUnsubscribesFromWidget [

	| presenter adapter handler |
	presenter := application instantiate: SpCheckBoxPresenter.
	presenter build.
	adapter := presenter adapter.
	handler := adapter widgetEventHandlers keys first.
	self assert: (adapter widget eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter widget eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testCheckBoxAdapterUpdatesPresenterState [

	| presenter adapter |
	presenter := application instantiate: SpCheckBoxPresenter.
	presenter build.
	adapter := presenter adapter.
	self deny: presenter state.

	adapter widget checked: true.
	self assert: presenter state.

	adapter unsubscribe.
	adapter widget checked: false.
	self assert: presenter state
]

{ #category : #tests }
SpToploAdapterTest >> testCodeAdapterFollowsSyntaxHighlight [

	| code numberOfColors |
	code := application instantiate: SpCodePresenter.
	code
		text: '"comment" 42';
		withoutSyntaxHighlight;
		open.
	numberOfColors := [
		                  self waitUntilUIRedrawed.
		                  (#( 1 11 ) collect: [ :index | backend colorOfText: code adapter at: index ]) asSet size ].
	self assert: numberOfColors value equals: 1.

	code withSyntaxHighlight.
	self assert: numberOfColors value equals: 2.

	code withoutSyntaxHighlight.
	self assert: numberOfColors value equals: 1
]

{ #category : #tests }
SpToploAdapterTest >> testCodeAdapterStylesKnownVariables [

	| code |
	code := application instantiate: SpCodePresenter.
	code beForScripting.
	code interactionModel bindingOf: 'known'.
	code
		text: 'known + unknown';
		open.
	self waitUntilUIRedrawed.

	self assert: (backend colorOfText: code adapter at: 1) equals: (backend colorOfCodeStyle: #tempVar).
	self assert: (backend colorOfText: code adapter at: 9) equals: (backend colorOfCodeStyle: #undefinedIdentifier)
]

{ #category : #tests }
SpToploAdapterTest >> testCodeAdapterSubmitsActionOnSaveAccepted [

	| presenter adapter wasSubmitted |
	presenter := application instantiate: SpCodePresenter.
	wasSubmitted := false.
	presenter whenSubmitDo: [ :text | wasSubmitted := true ].
	presenter build.
	adapter := presenter adapter.
	adapter widget dispatchEvent: ToAlbumSaveAcceptedEvent new.
	self assert: wasSubmitted.

	wasSubmitted := false.
	adapter unsubscribe.
	adapter widget dispatchEvent: ToAlbumSaveAcceptedEvent new.
	self deny: wasSubmitted
]

{ #category : #tests }
SpToploAdapterTest >> testCodeAdapterUnsubscribesFromWidget [

	| presenter adapter handler |
	presenter := application instantiate: SpCodePresenter.
	presenter build.
	adapter := presenter adapter.
	handler := adapter widgetEventHandlers keys first.
	self assert: (adapter widget eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter widget eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testColumnViewAdapterUnsubscribesFromWidget [

	| presenter adapter handlers |
	presenter := application instantiate: SpTablePresenter.
	presenter items: #( 'a' 'b' 'c' ).
	presenter addColumn: (SpStringTableColumn title: 'Col' evaluated: #asString).
	presenter build.
	adapter := presenter adapter.
	handlers := adapter widgetEventHandlers keys.
	self assert: handlers size equals: 2.
	handlers do: [ :each | self assert: (adapter widget list eventDispatcher hasHandler: each) ].

	adapter unsubscribe.
	handlers do: [ :each | self deny: (adapter widget list eventDispatcher hasHandler: each) ].
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testDropListAdapterUnsubscribesFromWidget [

	| presenter adapter handler |
	presenter := application instantiate: SpDropListPresenter.
	presenter items: #( 'item 1' 'item 2' ).
	presenter build.
	adapter := presenter adapter.
	handler := adapter widgetEventHandlers keys first.
	self assert: (adapter widget eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter widget eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testDropListAdapterUpdatesPresenterSelection [

	| presenter adapter |
	presenter := application instantiate: SpDropListPresenter.
	presenter items: #( 'item 1' 'item 2' ).
	presenter build.
	adapter := presenter adapter.
	self assert: presenter selectedIndex equals: 1.

	adapter widget selecter selectIndex: 2.
	self assert: presenter selectedIndex equals: 2.

	adapter unsubscribe.
	adapter widget selecter selectIndex: 1.
	self assert: presenter selectedIndex equals: 2
]

{ #category : #tests }
SpToploAdapterTest >> testElementAdapterSubscribeToWidgetEvent [

	| presenter adapter wasCalled handler |
	presenter := application instantiate: SpLabelPresenter.
	presenter build.
	adapter := presenter adapter.
	wasCalled := false.
	handler := adapter subscribeToWidgetEvent: BlClickEvent do: [ wasCalled := true ].
	self assert: (adapter widgetEventHandlers includesKey: handler).
	self assert: (adapter widget eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter widget eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testEnableDragAndDropOnAnOpenPresenter [

	{
		SpLabelPresenter.
		SpTablePresenter } do: [ :presenterClass |
			| presenter |
			presenter := presenterClass newApplication: application.
			presenter open.
			presenter
				dragEnabled: true;
				dropEnabled: true.
			self assert: presenter dragEnabled.
			self assert: presenter dropEnabled ]
]

{ #category : #tests }
SpToploAdapterTest >> testHideAnOpenPresenter [
	"After the button, the adapter of each presenter has its own way to follow the presenter"

	{
		SpButtonPresenter.
		SpTreeTablePresenter.
		SpImagePresenter.
		SpToolbarButtonPresenter.
		SpActionBarPresenter } do: [ :presenterClass |
			| presenter |
			presenter := presenterClass newApplication: application.
			presenter open.
			self waitUntilUIRedrawed.
			self assert: presenter adapter widget isVisible.

			presenter hide.
			self deny: presenter adapter widget isVisible.

			presenter show.
			self assert: presenter adapter widget isVisible ]
]

{ #category : #tests }
SpToploAdapterTest >> testLayoutAdapterForgetsTheBorderWidthOfTheOldLayout [

	| presenter child label window |
	presenter := SpPresenter newApplication: application.
	child := presenter newPresenter.
	child layout: (SpBoxLayout newTopToBottom
		 borderWidth: 30;
		 yourself).
	presenter layout: (SpBoxLayout newTopToBottom
		 add: child;
		 yourself).
	window := presenter open.
	[
		label := child newLabel
			         label: 'new';
			         yourself.
		child layout: (SpPanedLayout newTopToBottom
			 add: label;
			 yourself).
		self waitUntilUIRedrawed.
		self assert: label adapter widget boundsInSpace origin equals: child adapter widget boundsInSpace origin ] ensure: [ window close ]
]

{ #category : #tests }
SpToploAdapterTest >> testLayoutAdapterGivesItsMarginToANewScrollableLayout [

	| presenter child window |
	presenter := SpPresenter newApplication: application.
	child := presenter newPresenter.
	child layout: (SpScrollableLayout with: child newLabel).
	presenter layout: (SpBoxLayout newTopToBottom
		 add: child;
		 yourself).
	window := presenter open.
	[
		| margin |
		margin := child adapter widget margin.
		self deny: margin equals: BlInsets empty.
		child layout: SpBoxLayout newTopToBottom.
		self assert: child adapter widget margin equals: BlInsets empty.
		child layout: (SpScrollableLayout with: child newLabel).
		self assert: child adapter widget margin equals: margin ] ensure: [ window close ]
]

{ #category : #tests }
SpToploAdapterTest >> testLayoutAdapterKeepsTheBorderWidthOfTheNewLayout [

	| presenter child label window |
	presenter := SpPresenter newApplication: application.
	child := presenter newPresenter.
	child layout: SpBoxLayout newTopToBottom.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: child;
		 yourself).
	window := presenter open.
	[
		label := child newLabel
			         label: 'new';
			         yourself.
		child layout: (SpBoxLayout newTopToBottom
			 borderWidth: 30;
			 add: label;
			 yourself).
		self waitUntilUIRedrawed.
		self assert: label adapter widget boundsInSpace origin equals: child adapter widget boundsInSpace origin + 30 ] ensure: [ window close ]
]

{ #category : #tests }
SpToploAdapterTest >> testLayoutAdapterKeepsTheMarginGivenByItsParent [

	| presenter child window |
	presenter := SpPresenter newApplication: application.
	child := presenter newPresenter.
	child layout: SpBoxLayout newTopToBottom.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: child withConstraints: [ :constraints | constraints padding: 10 ];
		 yourself).
	window := presenter open.
	[
		child layout: (SpScrollableLayout with: child newLabel).
		self assert: child adapter widget margin equals: (BlInsets vertical: 10).
		child layout: SpBoxLayout newTopToBottom.
		self assert: child adapter widget margin equals: (BlInsets vertical: 10) ] ensure: [ window close ]
]

{ #category : #tests }
SpToploAdapterTest >> testLayoutAdapterShowsTheNewLayoutOfAChildAtItsPlace [

	| presenter child newLabel before after window childElement |
	presenter := SpPresenter newApplication: application.
	child := presenter newPresenter.
	child layout: (SpBoxLayout newTopToBottom
		 add: (child newLabel
			  label: 'old';
			  yourself);
		 yourself).
	before := presenter newLabel
		          label: 'before';
		          yourself.
	after := presenter newLabel
		         label: 'after';
		         yourself.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: before expand: false;
		 add: child;
		 add: after expand: false;
		 yourself).
	window := presenter open.
	[
		newLabel := child newLabel
			            label: 'new';
			            yourself.
		child layout: (SpBoxLayout newTopToBottom
			 add: newLabel;
			 yourself).
		self waitUntilUIRedrawed.
		self assert: newLabel adapter isNotNil.
		self assert: newLabel adapter widget isAttachedToSceneGraph.
		childElement := child adapter widget.
		self assert: (childElement parent childIndexOf: childElement) equals: (childElement parent childIndexOf: before adapter widget) + 1.
		self assert: (childElement parent childIndexOf: after adapter widget) equals: (childElement parent childIndexOf: childElement) + 1 ] ensure: [ window close ]
]

{ #category : #tests }
SpToploAdapterTest >> testLayoutAdapterShowsTheNewLayoutOfAnOpenPresenter [

	| presenter oldLabel newLabel window |
	presenter := SpPresenter newApplication: application.
	oldLabel := presenter newLabel
		            label: 'old';
		            yourself.
	newLabel := presenter newLabel
		            label: 'new';
		            yourself.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: oldLabel;
		 yourself).
	window := presenter open.
	[
		presenter layout: (SpBoxLayout newTopToBottom
			 add: newLabel;
			 yourself).
		self waitUntilUIRedrawed.
		self assert: newLabel adapter isNotNil.
		self assert: newLabel adapter widget isAttachedToSceneGraph.
		self deny: oldLabel adapter widget isAttachedToSceneGraph ] ensure: [ window close ]
]

{ #category : #tests }
SpToploAdapterTest >> testLayoutAdapterUnsubscribeRemovesLayoutSubscriptions [

	| presenter layout layoutAdapter |
	presenter := application instantiate: SpLabelPresenter.
	layout := SpBoxLayout newVertical.
	presenter layout: layout.
	presenter build.
	layoutAdapter := presenter adapter.
	self assert: layout announcer numberOfSubscriptions > 0.

	layoutAdapter unsubscribe.
	self assert: layout announcer numberOfSubscriptions equals: 0
]

{ #category : #tests }
SpToploAdapterTest >> testListAdapterUnsubscribesFromWidget [

	| presenter adapter handlers |
	presenter := application instantiate: SpListPresenter.
	presenter items: #( 'a' 'b' 'c' ).
	presenter build.
	adapter := presenter adapter.
	handlers := adapter widgetEventHandlers keys.
	self assert: handlers size equals: 2.
	handlers do: [ :each | self assert: (adapter widget eventDispatcher hasHandler: each) ].

	adapter unsubscribe.
	handlers do: [ :each | self deny: (adapter widget eventDispatcher hasHandler: each) ].
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testMillerAdapterUnsubscribesFromWidget [

	| presenter window adapter handler spaceRoot |
	presenter := application instantiate: SpMillerColumnPresenter.
	window := presenter asWindow open.
	adapter := presenter adapter.
	window adapter widget host universe pulse.
	spaceRoot := adapter list space root.
	handler := adapter widgetEventHandlers keys first.
	self assert: (spaceRoot eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (spaceRoot eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testNotebookAdapterUnsubscribesFromWidget [

	| presenter adapter handler |
	presenter := application instantiate: SpNotebookPresenter.
	presenter addPage: (SpNotebookPage title: 'Page 1' provider: [ SpLabelPresenter new ]).
	presenter build.
	adapter := presenter adapter.
	handler := adapter widgetEventHandlers keys first.
	self assert: (adapter widget itemList eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter widget itemList eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testPaginatorAdapterUnsubscribesFromWidget [

	| presenter adapter handler |
	presenter := application instantiate: SpPaginatorPresenter.
	presenter build.
	adapter := presenter adapter.
	handler := adapter widgetEventHandlers keys first.
	self assert: (adapter list eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter list eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testRadioButtonAdapterUnsubscribesFromWidget [

	| presenter adapter handler |
	presenter := application instantiate: SpRadioButtonPresenter.
	presenter build.
	adapter := presenter adapter.
	handler := adapter widgetEventHandlers keys first.
	self assert: (adapter widget eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter widget eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testRadioButtonAdapterUpdatesPresenterState [

	| presenter otherPresenter adapter |
	presenter := application instantiate: SpRadioButtonPresenter.
	otherPresenter := application instantiate: SpRadioButtonPresenter.
	presenter associatedRadioButtons: { otherPresenter }.
	otherPresenter state: true.
	presenter build.
	otherPresenter build.
	adapter := presenter adapter.
	self deny: presenter state.

	adapter widget checked: true.
	self assert: presenter state.

	adapter unsubscribe.
	adapter widget checked: false.
	self assert: presenter state
]

{ #category : #tests }
SpToploAdapterTest >> testShortcutOfAWindow [

	| window performed |
	performed := false.
	window := (SpPresenter newApplication: application) asWindow.
	self bind: KeyboardKey F1 of: window toAction: [ performed := true ].
	window presenter layout: SpBoxLayout newTopToBottom.
	window open.
	self waitUntilUIRedrawed.
	window adapter widgetElement eventSimulator keyPress: KeyboardKey F1.
	self assert: performed
]

{ #category : #tests }
SpToploAdapterTest >> testShowContextMenu [

	{
		SpLabelPresenter.
		SpButtonPresenter.
		SpListPresenter.
		SpTablePresenter } do: [ :presenterClass |
			| presenter |
			presenter := presenterClass newApplication: application.
			presenter actionsWith: [ :group | group addActionWith: [ :action | action name: 'Action' ] ].
			presenter open.
			self waitUntilUIRedrawed.
			presenter showContextMenu.
			self assert: presenter adapter widget currentContextMenu items size equals: 1 ]
]

{ #category : #tests }
SpToploAdapterTest >> testShowContextMenuWithoutMenu [

	{
		SpLabelPresenter.
		SpTextPresenter } do: [ :presenterClass |
			| presenter |
			presenter := presenterClass newApplication: application.
			presenter open.
			self waitUntilUIRedrawed.
			presenter showContextMenu.
			self deny: presenter adapter widget hasContextMenu ]
]

{ #category : #tests }
SpToploAdapterTest >> testToggleButtonAdapterUnsubscribesFromWidget [

	| presenter adapter handler |
	presenter := application instantiate: SpToggleButtonPresenter.
	presenter build.
	adapter := presenter adapter.
	handler := adapter widgetEventHandlers keys first.
	self assert: (adapter widget eventDispatcher hasHandler: handler).

	adapter unsubscribe.
	self deny: (adapter widget eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testToggleButtonAdapterUpdatesPresenterState [

	| presenter adapter |
	presenter := application instantiate: SpToggleButtonPresenter.
	presenter build.
	adapter := presenter adapter.
	self deny: presenter state.

	adapter widget checked: true.
	self assert: presenter state.

	adapter unsubscribe.
	adapter widget checked: false.
	self assert: presenter state
]

{ #category : #tests }
SpToploAdapterTest >> testTreeAdapterUnsubscribesFromWidget [

	| presenter adapter handlers |
	presenter := application instantiate: SpTreePresenter.
	presenter roots: #( 'root' ).
	presenter build.
	adapter := presenter adapter.
	handlers := adapter widgetEventHandlers keys.
	self assert: handlers size equals: 2.
	handlers do: [ :each | self assert: (adapter widget eventDispatcher hasHandler: each) ].

	adapter unsubscribe.
	handlers do: [ :each | self deny: (adapter widget eventDispatcher hasHandler: each) ].
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testTreeColumnViewAdapterUnsubscribesFromWidget [

	| presenter adapter handlers |
	presenter := application instantiate: SpTreeTablePresenter.
	presenter roots: #( 'root' ).
	presenter addColumn: (SpStringTableColumn title: 'Col' evaluated: #asString).
	presenter build.
	adapter := presenter adapter.
	handlers := adapter widgetEventHandlers keys.
	self assert: handlers size equals: 2.
	handlers do: [ :each | self assert: (adapter widget list eventDispatcher hasHandler: each) ].

	adapter unsubscribe.
	handlers do: [ :each | self deny: (adapter widget list eventDispatcher hasHandler: each) ].
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testWidgetElementOnElementAdapter [

	| labelPresenter |
	labelPresenter := application instantiate: SpLabelPresenter.
	labelPresenter build.
	self
		assert: labelPresenter adapter widgetElement
		identicalTo: labelPresenter adapter widget
]

{ #category : #tests }
SpToploAdapterTest >> testWidgetElementOnInnerWindowAdapter [

	| innerWindowPresenter |
	application adapterBindings useInnerWindowAdapter.
	innerWindowPresenter := (application instantiate: SpLabelPresenter) asWindow.
	innerWindowPresenter build.
	self
		assert: innerWindowPresenter adapter widgetElement
		identicalTo: innerWindowPresenter adapter widget.

	innerWindowPresenter open
]

{ #category : #tests }
SpToploAdapterTest >> testWidgetElementOnWindowAdapter [

	| windowPresenter |
	windowPresenter := (application instantiate: SpLabelPresenter) asWindow.
	windowPresenter build.
	self
		assert: windowPresenter adapter widgetElement
		identicalTo: windowPresenter adapter widget root.

	windowPresenter open.
	self assert: windowPresenter adapter widgetElement isAttachedToSceneGraph
]

{ #category : #tests }
SpToploAdapterTest >> testWindowAdapterUnsubscribesWhenSpaceClosed [

	| windowPresenter adapter handler |
	windowPresenter := (application instantiate: SpLabelPresenter) asWindow.
	windowPresenter open.
	adapter := windowPresenter adapter.
	handler := adapter subscribeToWidgetEvent: BlElementExtentChangedEvent on: adapter widget space do: [ :evt |  ].
	self assert: (adapter widgetEventHandlers includesKey: handler).
	self assert: (adapter widget space eventDispatcher hasHandler: handler).

	windowPresenter close.
	adapter widget host universe pulse.
	self deny: (adapter widget space eventDispatcher hasHandler: handler).
	self assertEmpty: adapter widgetEventHandlers
]

{ #category : #tests }
SpToploAdapterTest >> testWindowCloseWorksImmediatelyAfterOpen [

	| windowPresenter adapter space |
	windowPresenter := (application instantiate: SpLabelPresenter) asWindow.
	windowPresenter open.
	adapter := windowPresenter adapter.
	space := adapter widget.
	self assert: windowPresenter isOpen.
	self deny: windowPresenter isClosed.
	self assert: (application windows includes: windowPresenter).

	windowPresenter close.
	space host universe pulse.
	self deny: windowPresenter isOpen.
	self assert: windowPresenter isClosed.
	self deny: (application windows includes: windowPresenter).
	self deny: space isOpened
]
