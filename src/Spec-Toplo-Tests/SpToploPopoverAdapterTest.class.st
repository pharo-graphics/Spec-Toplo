Class {
	#name : #SpToploPopoverAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'anchorPresenter',
		'popover'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #'test - building' }
SpToploPopoverAdapterTest >> buildAnchorPresenter [

	anchorPresenter := SpButtonPresenter new
		                   application: application;
		                   label: 'Anchor';
		                   yourself.
	anchorPresenter open.
	self waitUntilUIRedrawed.
	^ anchorPresenter
]

{ #category : #'test - building' }
SpToploPopoverAdapterTest >> buildPopoverRelativeTo: aPresenter [

	| content |
	content := SpLabelPresenter new
		           application: application;
		           label: 'Popover';
		           yourself.
	popover := aPresenter newPopover.
	popover relativeTo: aPresenter.
	popover presenter: content.
	popover build.
	^ popover
]

{ #category : #'test - building' }
SpToploPopoverAdapterTest >> newFakeWindowMeasuredWidth: aWidth height: aHeight [

	| anchorElement anchorRoot |
	anchorElement := anchorPresenter adapter widget.
	anchorRoot := anchorElement parent ifNil: [ anchorElement ].
	^ SpToploPopoverAdapterTestWindow new
		  anchorElement: anchorElement
		  anchorRoot: anchorRoot
		  measuredWidth: aWidth
		  measuredHeight: aHeight;
		  yourself
]

{ #category : #running }
SpToploPopoverAdapterTest >> tearDown [

	popover ifNotNil: [ popover withAdapterDo: [ :adapter | adapter popupWindowHandler currentWindowDo: [ :aWindow | aWindow isOpened ifTrue: [ aWindow close ] ] ] ].
	super tearDown
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testClosingTheWindowClosesThePopover [

	| received |
	received := OrderedCollection new.
	self buildAnchorPresenter.
	self buildPopoverRelativeTo: anchorPresenter.
	popover whenClosedDo: [ received add: #closed ].
	popover eventHandler whenFocusLostDo: [ received add: #focusLost ].
	popover popup.
	self waitUntilUIRedrawed.
	anchorPresenter withWindowDo: [ :window | window close ].
	self assert: received asArray equals: #( focusLost closed ).
	self deny: (application windows includes: popover)
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testDismissClosesThePopover [

	| isClosed |
	isClosed := false.
	self buildAnchorPresenter.
	self buildPopoverRelativeTo: anchorPresenter.
	popover whenClosedDo: [ isClosed := true ].
	popover popup.
	self assert: (application windows includes: popover).
	popover dismiss.
	self assert: isClosed.
	self deny: (application windows includes: popover)
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testFocusHandlersDoNotRunWithoutTransferOfTheFocus [

	| received |
	received := OrderedCollection new.
	self buildAnchorPresenter.
	self buildPopoverRelativeTo: anchorPresenter.
	popover doNotTransferFocus.
	popover eventHandler
		whenFocusReceivedDo: [ received add: #focusReceived ];
		whenFocusLostDo: [ received add: #focusLost ].
	popover popup.
	popover dismiss.
	self assertEmpty: received
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testFocusHandlersRunOnceWithoutPresenter [

	| received |
	received := OrderedCollection new.
	self buildAnchorPresenter.
	popover := anchorPresenter newPopover.
	popover relativeTo: anchorPresenter.
	popover eventHandler
		whenFocusReceivedDo: [ received add: #focusReceived ];
		whenFocusLostDo: [ received add: #focusLost ].
	popover popup.
	self waitUntilUIRedrawed.
	popover dismiss.
	self waitUntilUIRedrawed.
	self assert: received asArray equals: #( focusReceived focusLost )
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testFocusHandlersRunWhenThePopoverOpensAndCloses [

	| received |
	received := OrderedCollection new.
	self buildAnchorPresenter.
	self buildPopoverRelativeTo: anchorPresenter.
	popover eventHandler
		whenFocusReceivedDo: [ received add: #focusReceived ];
		whenFocusLostDo: [ received add: #focusLost ].
	popover popup.
	self assert: received asArray equals: #( focusReceived ).
	popover dismiss.
	self assert: received asArray equals: #( focusReceived focusLost )
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testPopoverCanOpenAgainWhenItCloses [

	| mustOpenAgain |
	self buildAnchorPresenter.
	self buildPopoverRelativeTo: anchorPresenter.
	mustOpenAgain := true.
	popover whenClosedDo: [
		mustOpenAgain ifTrue: [
			mustOpenAgain := false.
			popover popup ] ].
	popover popup.
	self waitUntilUIRedrawed.
	popover dismiss.
	self waitUntilUIRedrawed.
	self assert: popover adapter widget isAttachedToSceneGraph
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testPopoverWidgetContainsContentPresenter [

	| content |
	self buildAnchorPresenter.
	content := SpLabelPresenter new
		application: application;
		label: 'Popover Content';
		yourself.
	popover := anchorPresenter newPopover.
	popover relativeTo: anchorPresenter.
	popover presenter: content.
	popover build.

	self assert: popover adapter widget children isNotEmpty.
	self assert: popover adapter widget children first equals: content adapter widget
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testPopupModalPointingToUsesRectangleForRightPosition [

	| fakeWindow rectangle expectedPosition |
	self buildAnchorPresenter.
	self buildPopoverRelativeTo: anchorPresenter.
	popover bePositionRight.
	fakeWindow := self newFakeWindowMeasuredWidth: 120 height: 50.
	rectangle := 25 @ 35 extent: 40 @ 12.
	expectedPosition := fakeWindow anchorRoot globalPointToLocal: rectangle right @ rectangle top.
	self assert: (popover adapter popupPositionFor: fakeWindow pointingTo: rectangle) equals: expectedPosition
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testPopupModalWithoutRectangleUsesAnchorBoundsForBottomPosition [

	| fakeWindow anchorBounds centeredX |
	self buildAnchorPresenter.
	self buildPopoverRelativeTo: anchorPresenter.
	popover bePositionBottom.
	fakeWindow := self newFakeWindowMeasuredWidth: 150 height: 60.
	anchorBounds := (fakeWindow anchorElement bounds inParent: fakeWindow anchorRoot) bounds.
	centeredX := anchorBounds topCenter x - (fakeWindow measuredWidth / 2.0).
	self assert: (popover adapter popupPositionFor: fakeWindow pointingTo: nil) equals: centeredX @ anchorBounds bottom
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testPopupOfADisabledAnchorDoesNotOpen [

	self buildAnchorPresenter.
	self buildPopoverRelativeTo: anchorPresenter.
	anchorPresenter disable.
	popover popup.
	self deny: (application windows includes: popover)
]

{ #category : #tests }
SpToploPopoverAdapterTest >> testPopupTransfersFocusToContentButton [

	| contentButton content |
	self buildAnchorPresenter.
	content := SpPresenter new
		application: application;
		yourself.
	contentButton := content newButton
		label: 'Action';
		yourself.
	content layout: (SpBoxLayout newVertical
		add: contentButton;
		yourself).
	popover := anchorPresenter newPopover.
	popover relativeTo: anchorPresenter.
	popover presenter: content.
	popover bePositionBottom.
	popover popup.
	self waitUntilUIRedrawed.
	self assert: contentButton adapter widget isFocused
]
