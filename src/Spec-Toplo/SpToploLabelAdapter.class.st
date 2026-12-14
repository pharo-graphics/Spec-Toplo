"
I'm a Spec adapter for `SpLabelPresenter`.
"
Class {
	#name : #SpToploLabelAdapter,
	#superclass : #SpToploWidgetAdapter,
	#traits : 'SpToploTWithContextMenu',
	#classTraits : 'SpToploTWithContextMenu classTrait',
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #accessing }
SpToploLabelAdapter >> backgroundColor [

	^ widget attributesBuilder attributes
		  detect: [ :att | att isKindOf: BlTextBackgroundAttribute ]
		  ifFound: [ :attribute | attribute paint ]
		  ifNone: [ ^ nil ]
]

{ #category : #factory }
SpToploLabelAdapter >> buildWidget [

	^ ToLabel new
]

{ #category : #testing }
SpToploLabelAdapter >> canWrap [
	"SpLinkPresenter has no wrapping in Spec yet. Remove this check once it has one."

	self flag: #todo. "This should be removed as soon as Spec will support wrapping in the Link presenter."
	^ model respondsTo: #isWrap
]

{ #category : #accessing }
SpToploLabelAdapter >> font [
	
	^ self notYetImplemented
]

{ #category : #accessing }
SpToploLabelAdapter >> label [
	
	^ widget text asString
]

{ #category : #accessing }
SpToploLabelAdapter >> numberOfLines [

	^ self widget isMultiLine
		  ifTrue: [ self widget innerElement numberOfLines ]
		  ifFalse: [ 1 ]
]

{ #category : #initialization }
SpToploLabelAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model whenLabelChangedDo: [ self updateLabel ].
	self canWrap ifTrue: [ model whenWrapChangedDo: [ self updateWrap ] ]
]

{ #category : #initialization }
SpToploLabelAdapter >> updateAll [

	super updateAll.

	self
		updateLabel;
		updateWrap;
		updateMenu;
		updateBackgroundColor
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateBackgroundColor [

	model displayBackgroundColor ifNotNil: [ :block | (block cull: model label) ifNotNil: [ :color | widget attributesBuilder background: color ] ]
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateLabel [

	widget text: model label
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateWrap [

	self canWrap ifTrue: [ widget wrap: model isWrap ]
]
