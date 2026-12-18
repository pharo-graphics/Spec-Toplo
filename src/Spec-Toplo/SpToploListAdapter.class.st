"
I'm a Spec adapter for `SpListPresenter`.

## Variables

### Instance variables

- **header** (`ToElement`): shows the title of the list above its items. It is `nil` when the list has no title.
"
Class {
	#name : #SpToploListAdapter,
	#superclass : #SpToploAbstractListAdapter,
	#traits : 'SpToploTWithDecoratedItems',
	#classTraits : 'SpToploTWithDecoratedItems classTrait',
	#instVars : [
		'header'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #testing }
SpToploListAdapter >> headerLabel [
	"Answer the label that shows the title of the list, or nil if the list has no title."

	^ header ifNotNil: [ header childAt: 1 ]
]

{ #category : #testing }
SpToploListAdapter >> isShowColumnHeaders [

	^ header isNotNil
]

{ #category : #factory }
SpToploListAdapter >> newHeader [
	"Answer an element that looks like the header of a ToTableElement."

	| label |
	label := ToLabel text: model headerTitle.
	label addTokenNamed: #'font-weight-attribute' withValue: BlFontWeightAttribute bold.
	^ ToElement new
		  layout: BlLinearLayout horizontal;
		  hMatchParent;
		  vFitContent;
		  padding: (BlInsets horizontal: 6 vertical: 10);
		  addChild: label;
		  yourself
]

{ #category : #'instance creation' }
SpToploListAdapter >> newItemElementFor: anItem [
	"Answer a new `BlElement` to represent the received item. In the case of the SpListPresenter, the item is one of the objects set in the collection via `SpAbstractListPresenter>>#items:` (so, it's not a wrapper)."

	| labeledIcon |
	labeledIcon := ToLabeledIcon new
		               startInterspace: 10;
		               hMatchParent;
		               yourself.

	model hasIcons ifTrue: [ labeledIcon iconImage: (model iconFor: anItem) ].

	labeledIcon labelText: (model displayValueFor: anItem) asRopedText.
	self decorate: labeledIcon for: anItem.

	^ labeledIcon
]

{ #category : #'updating widget' }
SpToploListAdapter >> refreshWidgetHeaderTitle [

	header ifNotNil: [ header removeFromParent ].
	header := model hasHeaderTitle ifTrue: [ self newHeader ].
	header ifNotNil: [ widget addChildFirst: header ]
]

{ #category : #initialization }
SpToploListAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model whenIconsChangedDo: [ self refreshWidgetList ]
]

{ #category : #protocol }
SpToploListAdapter >> takeKeyboardFocus [
	self flag: 'toBeImplemented'
]

{ #category : #initialization }
SpToploListAdapter >> updateAll [

	super updateAll.
	self refreshWidgetHeaderTitle
]
