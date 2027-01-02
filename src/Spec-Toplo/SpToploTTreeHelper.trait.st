Trait {
	#name : #SpToploTTreeHelper,
	#instVars : [
		'suspendUpdateSelection',
		'isChangingSeveralPaths'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'updating presenter' }
SpToploTTreeHelper >> activateOnDoubleClick [

	self model isActiveOnDoubleClick ifTrue: [ self activateSelectedRow ]
]

{ #category : #'updating presenter' }
SpToploTTreeHelper >> activateOnSingleClickAt: newlySelectedPaths [
	"As with Morphic, a click on a row that is already selected does not activate it."

	(newlySelectedPaths isNotEmpty and: [ self model isActiveOnSingleClick ]) ifTrue: [ self model doActivateAtPath: newlySelectedPaths first ]
]

{ #category : #'updating presenter' }
SpToploTTreeHelper >> activateSelectedRow [

	self model selection isEmpty ifFalse: [ self model doActivateSelected ]
]

{ #category : #'updating presenter' }
SpToploTTreeHelper >> announceExpansion: aBoolean of: aCollection [

	self model announce: (SpTreeExpansionChanged new
		 expanded: aBoolean;
		 items: aCollection;
		 yourself)
]

{ #category : #private }
SpToploTTreeHelper >> changePaths: aCollectionOfPaths expanded: aBoolean with: aBlock [
	"The widget announces each row that aBlock changes, but the presenter must be notified only once for all the paths."

	isChangingSeveralPaths := true.
	[ aCollectionOfPaths do: aBlock ] ensure: [ isChangingSeveralPaths := false ].
	self announceExpansion: aBoolean of: (aCollectionOfPaths collect: [ :path | self itemAtPath: path ])
]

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
SpToploTTreeHelper >> collapsePaths: aCollectionOfPaths [

	self changePaths: aCollectionOfPaths expanded: false with: [ :path | self collapsePath: path ]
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
SpToploTTreeHelper >> expandPaths: aCollectionOfPaths [

	self changePaths: aCollectionOfPaths expanded: true with: [ :path | self expandPath: path ]
]

{ #category : #'expanding-collapsing' }
SpToploTTreeHelper >> expandRoots [

	self treeWidget expandRoots
]

{ #category : #'updating presenter' }
SpToploTTreeHelper >> giveSelectionToPresenter [
	"Answer the selected paths that the presenter did not have. I do nothing while the widget receives the selection of the presenter."

	| selecter selectedIndexes selectedPaths previousPaths |
	suspendUpdateSelection ifTrue: [ ^ #(  ) ].
	selecter := self treeWidget selecter.
	selectedIndexes := selecter selectedIndexes asArray.
	"Toplo keeps the selected indexes sorted. As Morphic fast tables do, put the last selected index first"
	(selectedIndexes includes: selecter currentIndex) ifTrue: [ selectedIndexes := (selectedIndexes copyWithout: selecter currentIndex) copyWithFirst: selecter currentIndex ].
	selectedPaths := selectedIndexes collect: [ :index | (self treeWidget dataSource pathOfIndex: index) asArray ].
	previousPaths := self model selection selectedPaths collect: [ :path | path asArray ].
	selectedPaths = previousPaths ifTrue: [ ^ #(  ) ].
	self suspendUpdateSelectionDuring: [ self model selection selectPaths: selectedPaths ].
	^ selectedPaths difference: previousPaths
]

{ #category : #initialization }
SpToploTTreeHelper >> initializeTreeHelper [

	suspendUpdateSelection := false.
	isChangingSeveralPaths := false
]

{ #category : #'expanding-collapsing' }
SpToploTTreeHelper >> isExpanded: aPath [

	^ (self shownItemAtPath: aPath) ifNil: [ false ] ifNotNil: [ :item | item isExpanded ]
]

{ #category : #accessing }
SpToploTTreeHelper >> itemAtPath: aPath [
	"The widget does not know the items below a collapsed row, so I ask the presenter for them. The roots come from the widget, because the user can sort them."

	| roots |
	aPath ifEmpty: [ ^ nil ].
	roots := self treeWidget dataSource roots collect: [ :root | root dataItem ].
	^ self model itemAt: aPath first of: roots then: aPath allButFirst
]

{ #category : #accessing }
SpToploTTreeHelper >> scrollToSelection [

	self whenSelectionIsUpToDateDo: [ self treeWidget selecter selectedIndexes ifNotEmpty: [ :indexes | self treeWidget scrollToDataSourcePosition: indexes first ] ]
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
SpToploTTreeHelper >> subscribeToExpansion [
	"The widget announces only the item that it expands deeply, but the presenter must be notified for the items below it too."

	self
		subscribeToWidgetEvent: ToTreeDataItemWrapperExpandedEvent on: self treeWidget do: [ :event |
			self transferExpansion: true of: event wrapper.
			event deeply ifTrue: [ event wrapper childWrappers do: [ :wrapper | self transferExpansion: true of: wrapper ] ] ];
		subscribeToWidgetEvent: ToTreeDataItemWrapperCollapsedEvent on: self treeWidget do: [ :event | self transferExpansion: false of: event wrapper ]
]

{ #category : #initialization }
SpToploTTreeHelper >> suspendUpdateSelectionDuring: aBlock [

	suspendUpdateSelection := true.
	aBlock ensure: [ suspendUpdateSelection := false ]
]

{ #category : #'updating presenter' }
SpToploTTreeHelper >> transferExpansion: aBoolean of: aWrapper [

	isChangingSeveralPaths ifFalse: [ self announceExpansion: aBoolean of: { aWrapper dataItem } ]
]

{ #category : #'updating presenter' }
SpToploTTreeHelper >> transferSelection [
	"Give the selection of the widget to the presenter, unless the widget is receiving it from the presenter. A new selected row comes from the user, so it can activate this row."

	suspendUpdateSelection ifTrue: [ ^ self ].
	self whenSelectionIsUpToDateDo: [ self activateOnSingleClickAt: self giveSelectionToPresenter ]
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
