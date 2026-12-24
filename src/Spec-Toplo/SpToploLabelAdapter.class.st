"
I'm a Spec adapter for `SpLabelPresenter`.
"
Class {
	#name : #SpToploLabelAdapter,
	#superclass : #SpToploWidgetAdapter,
	#traits : 'SpToploTWithContextMenu + SpToploTWithDecoratedText',
	#classTraits : 'SpToploTWithContextMenu classTrait + SpToploTWithDecoratedText classTrait',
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

	model
		whenLabelChangedDo: [ self updateLabel ];
		whenWrapChangedDo: [ self updateWrap ]
]

{ #category : #testing }
SpToploLabelAdapter >> textAttributes [

	^ widget text attributesAt: 1
]

{ #category : #accessing }
SpToploLabelAdapter >> textColorIn: aStyle [
	"Style sheets give the color of a label as a drawing color"

	^ (aStyle colorOf: SpDrawStyle) ifNil: [ super textColorIn: aStyle ]
]

{ #category : #initialization }
SpToploLabelAdapter >> updateAll [

	super updateAll.

	self
		updateLabel;
		updateWrap;
		updateMenu
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateBackgroundColor [

	model displayBackgroundColor ifNotNil: [ :block | widget attributesBuilder background: ((block cull: model label) ifNil: [ Color transparent ]) ]
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateLabel [
	"The styles can depend on the label."

	widget text: model label.
	self
		decorateText: widget as: model for: model label;
		updateBackgroundColor
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateStyle [
	"The display blocks win over the style sheet, so they are applied again"

	super updateStyle.
	self decorateText: widget as: model for: model label
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateWrap [

	widget wrap: model isWrap
]
