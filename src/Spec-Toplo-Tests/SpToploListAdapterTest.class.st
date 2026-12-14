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

{ #category : #tests }
SpToploListAdapterTest >> testSelectAfterChangingTheItemsInTheSameFrame [
	"This is what happens in the action of a button or of any other event."

	| selectedItems |
	self buildListPresenter.
	listPresenter selectFirst.
	self waitUntilUIRedrawed.
	selectedItems := OrderedCollection new.
	listPresenter whenSelectedItemChangedDo: [ :item | selectedItems add: item ].
	listPresenter adapter widgetSpace deferAndSettle: [
		listPresenter
			items: #( #b #c );
			selectFirst ].
	self assert: listPresenter selectedItem equals: #b.
	self assert: listPresenter adapter widget selecter selectedIndexes equals: #( 1 ).
	self assert: selectedItems asArray equals: #( nil #b )
]

{ #category : #tests }
SpToploListAdapterTest >> testSelectInTheWidgetAndInThePresenterInTheSameFrame [
	"The widget and the presenter must not exchange their selections endlessly."

	self buildListPresenter.
	listPresenter adapter widgetSpace deferAndSettle: [
		listPresenter adapter widget selecter selectOnlyIndex: 3.
		listPresenter selectIndex: 2 ].
	self assert: listPresenter selectedItem equals: #b.
	self assert: listPresenter adapter widget selecter selectedIndexes equals: #( 2 )
]
