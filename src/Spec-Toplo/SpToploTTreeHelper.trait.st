Trait {
	#name : #SpToploTTreeHelper,
	#instVars : [
		'suspendUpdateSelection'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'expanding-collapsing' }
SpToploTTreeHelper >> collapseAll [

	self treeWidget collapseAll
]

{ #category : #'expanding-collapsing' }
SpToploTTreeHelper >> collapsePath: aPath [
	"Toplo forgets the items below a collapsed one, so there is nothing to collapse when a parent of the item is collapsed."

	(self shownItemAtPath: aPath) ifNotNil: [ :item | item collapse ]
]

{ #category : #'expanding-collapsing' }
SpToploTTreeHelper >> expandAll [

	self treeWidget expandAll
]

{ #category : #'expanding-collapsing' }
SpToploTTreeHelper >> expandPath: aPath [
	"itemsAtPath: expands the parents of the last item."

	(self treeWidget dataSource itemsAtPath: aPath) ifNotEmpty: [ :items | items last expand ]
]

{ #category : #'expanding-collapsing' }
SpToploTTreeHelper >> expandRoots [

	self treeWidget expandRoots
]

{ #category : #'expanding-collapsing' }
SpToploTTreeHelper >> isExpanded: aPath [

	^ (self shownItemAtPath: aPath) ifNil: [ false ] ifNotNil: [ :item | item isExpanded ]
]

{ #category : #'updating presenter' }
SpToploTTreeHelper >> selectOnlyRowInPresenter: anIndex [

	self model selection selectPaths: { (self treeWidget dataSource pathOfIndex: anIndex) asArray }
]

{ #category : #initialization }
SpToploTTreeHelper >> selectPath: aPath [

	| items index |
	aPath ifEmpty: [ ^ self treeWidget selecter deselectAll ].

	items := self treeWidget dataSource itemsAtPath: aPath.
	index := items last position.

	self model selection isMultipleSelection
		ifTrue: [ self treeWidget selecter selectIndex: index ]
		ifFalse: [ self treeWidget selecter selectOnlyIndex: index ]
]

{ #category : #accessing }
SpToploTTreeHelper >> selectedPaths [

	| widgetPaths modelPaths |
	widgetPaths := self treeWidget selecter selectedIndexes collect: [ :each |
		               (self treeWidget dataSource pathOfIndex: each) asArray ].
	"Toplo keeps the selected indexes sorted: answer them in the order of the presenter selection"
	modelPaths := (self model selection selectedPaths collect: [ :each | each asArray ]) select: [ :each |
		              widgetPaths includes: each ].
	^ modelPaths , (widgetPaths reject: [ :each | modelPaths includes: each ])
]

{ #category : #accessing }
SpToploTTreeHelper >> shownItemAtPath: aPath [
	"Answer the wrapper of the item at this path, or nil if the tree does not show it because a parent is collapsed. Unlike itemsAtPath:, I do not expand the parents."

	| item siblings |
	item := nil.
	siblings := self treeWidget dataSource roots.
	aPath do: [ :index |
		item := siblings at: index ifAbsent: [ ^ nil ].
		siblings := item childWrappers select: [ :child | child parentWrapper = item ] ].
	^ item
]

{ #category : #initialization }
SpToploTTreeHelper >> suspendUpdateSelectionDuring: aBlock [

	suspendUpdateSelection := true.
	aBlock ensure: [ suspendUpdateSelection := false ]
]

{ #category : #'updating presenter' }
SpToploTTreeHelper >> transferSelection [
	"Give the selection of the widget to the presenter, unless the widget is receiving it from the presenter."

	suspendUpdateSelection ifTrue: [ ^ self ].
	self whenSelectionIsUpToDateDo: [
		| selecter selectedIndexes selectedPaths |
		selecter := self treeWidget selecter.
		selectedIndexes := selecter selectedIndexes asArray.
		"Toplo keeps the selected indexes sorted. As Morphic fast tables do, put the last selected index first"
		(selectedIndexes includes: selecter currentIndex) ifTrue: [ selectedIndexes := (selectedIndexes copyWithout: selecter currentIndex) copyWithFirst: selecter currentIndex ].
		selectedPaths := selectedIndexes collect: [ :each | (self treeWidget dataSource pathOfIndex: each) asArray ].
		selectedPaths = self model selection selectedPaths ifFalse: [ self suspendUpdateSelectionDuring: [ self model selection selectPaths: selectedPaths ] ] ]
]

{ #category : #initialization }
SpToploTTreeHelper >> treeWidget [

	^ self shouldBeImplemented
]

{ #category : #'updating widget' }
SpToploTTreeHelper >> updateSelection [
	"Give the selection of the presenter to the widget, unless the presenter is receiving it from the widget."

	suspendUpdateSelection ifTrue: [ ^ self ].
	self whenTreeIsUpToDateDo: [
		self suspendUpdateSelectionDuring: [
			self treeWidget selecter deselectAll.
			self model selection selectedPaths do: [ :each | self selectPath: each ] ] ]
]

{ #category : #'updating widget' }
SpToploTTreeHelper >> whenSelectionIsUpToDateDo: aBlock [
	"The application can replace the roots, then select other items in the same frame. The widget receives this selection one step after the roots and applies it one step later, so I wait for the third step."

	self whenTreeIsUpToDateDo: [ self whenTreeIsUpToDateDo: [ self whenTreeIsUpToDateDo: aBlock ] ]
]

{ #category : #'updating widget' }
SpToploTTreeHelper >> whenTreeIsUpToDateDo: aBlock [
	"Toplo waits for the next layout to change the items and the selection of a displayed tree. Evaluate aBlock after these changes, to not read or replace a selection that is out of date."

	self treeWidget isAttachedToSceneGraph ifTrue: [ self treeWidget postponeAction: aBlock ] ifFalse: [ aBlock value ]
]
