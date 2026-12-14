Class {
	#name : #SpToploTreeAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'treePresenter',
		'treeTablePresenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #'test - building' }
SpToploTreeAdapterTest >> buildTreePresenter [

	treePresenter := SpTreePresenter new
		                 roots: { #rootA. #rootB };
		                 children: [ :item | #(  ) ].
	treePresenter application: application.
	^ treePresenter build
]

{ #category : #'test - building' }
SpToploTreeAdapterTest >> buildTreeTablePresenter [

	| column |
	column := SpStringTableColumn new
		          title: 'Name';
		          yourself.

	treeTablePresenter := SpTreeTablePresenter new
		                      roots: { #rootA. #rootB };
		                      children: [ :item | #(  ) ];
		                      addColumn: column.
	treeTablePresenter application: application.
	^ treeTablePresenter build
]

{ #category : #tests }
SpToploTreeAdapterTest >> testDisplayColorAndBold [

	| rootA rootB |
	treePresenter := SpTreePresenter new
		                 roots: { #rootA. #rootB };
		                 children: [ :item | #(  ) ];
		                 displayColor: [ :item | item = #rootB ifTrue: [ Color red ] ];
		                 displayBold: [ :item | item = #rootB ];
		                 yourself.
	treePresenter application: application.
	treePresenter open.
	self waitUntilUIRedrawed.
	rootA := self textAttributesOf: #rootA.
	rootB := self textAttributesOf: #rootB.
	self denyCollection: rootA includesAny: {
		(BlTextForegroundAttribute paint: Color red).
		BlFontWeightAttribute bold }.
	self assertCollection: rootB includesAll: {
		(BlTextForegroundAttribute paint: Color red).
		BlFontWeightAttribute bold }
]

{ #category : #tests }
SpToploTreeAdapterTest >> testTreeCanBeBuiltInMultipleSelectionMode [

	treePresenter := SpTreePresenter new
		                 roots: { #rootA. #rootB };
		                 children: [ :item | #(  ) ];
		                 beMultipleSelection.
	treePresenter application: application.
	treePresenter build.

	self assert:
		treePresenter adapter widget selecter isMultipleSelection
]

{ #category : #tests }
SpToploTreeAdapterTest >> testTreeStartsInSingleSelectionMode [

	self buildTreePresenter.

	self assert: treePresenter adapter widget selecter isSingleSelection
]

{ #category : #tests }
SpToploTreeAdapterTest >> testTreeTableSelectionUpdateReplacesPreviousIndexes [

	| column |
	column := SpStringTableColumn new
		          title: 'Name';
		          yourself.

	treeTablePresenter := SpTreeTablePresenter new
		                      roots: { #rootA. #rootB };
		                      children: [ :item | #(  ) ];
		                      addColumn: column;
		                      beMultipleSelection.
	treeTablePresenter application: application.
	treeTablePresenter build.

	treeTablePresenter selectPaths: {
			#( 1 ).
			#( 2 ) }.
	self
		assert:
		treeTablePresenter adapter treeWidget selecter selectedIndexes
		equals: #( 1 2 ).

	treeTablePresenter selection
		clearSelection;
		selectPaths: { #( 1 ) }.

	self
		assert:
		treeTablePresenter adapter treeWidget selecter selectedIndexes
		equals: #( 1 )
]

{ #category : #accessing }
SpToploTreeAdapterTest >> textAttributesOf: anItem [

	| node |
	node := treePresenter adapter widget nodes detect: [ :each | each holder dataItem = anItem ].
	^ node children first label text attributesAt: 1
]
