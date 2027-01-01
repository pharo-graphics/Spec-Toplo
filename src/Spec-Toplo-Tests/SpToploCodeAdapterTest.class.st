"
I test the context menu of a code.
"
Class {
	#name : #SpToploCodeAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'codePresenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #running }
SpToploCodeAdapterTest >> setUp [

	super setUp.
	codePresenter := SpCodePresenter newApplication: application
]

{ #category : #tests }
SpToploCodeAdapterTest >> testContextMenu [

	| entries |
	codePresenter build.
	entries := self menuEntriesOf: codePresenter.
	self assertCollection: entries first includesAll: #( 'Do it' 'Debug it' 'Inspect it' 'Print it' ).
	self assert: entries second equals: #( 'Code search' ).
	self assert: entries third equals: #( 'Copy' 'Cut' 'Paste' 'Paste...' )
]

{ #category : #tests }
SpToploCodeAdapterTest >> testContextMenuAcceptsAndCancels [

	| requests |
	requests := OrderedCollection new.
	codePresenter
		whenSubmitDo: [ :text | requests add: 'accept' ];
		whenResetDo: [ requests add: 'cancel' ];
		build.
	(codePresenter adapter menuPresenterIfAbsent: [ self fail ]) menuGroups last menuItems do: [ :item | item performMenuActionWith: nil ].
	self assert: requests asArray equals: #( 'accept' 'cancel' )
]

{ #category : #tests }
SpToploCodeAdapterTest >> testContextMenuDoesNotTakeTheFontOfTheCode [

	| widget |
	codePresenter open.
	self waitUntilUIRedrawed.
	codePresenter showContextMenu.
	self waitUntilUIRedrawed.
	widget := codePresenter adapter widget.
	self deny: (widget valueOfTokenNamed: #'font-name') equals: (widget parent valueOfTokenNamed: #'font-name').
	self assert: (widget currentContextMenu valueOfTokenNamed: #'font-name') equals: (widget parent valueOfTokenNamed: #'font-name')
]

{ #category : #tests }
SpToploCodeAdapterTest >> testContextMenuWhenTheApplicationOverridesIt [

	codePresenter
		overridingContextMenu;
		actionsWith: [ :group | group addActionWith: [ :action | action name: 'Translate' ] ];
		build.
	self assert: (self menuEntriesOf: codePresenter) equals: #( #( 'Translate' ) )
]
