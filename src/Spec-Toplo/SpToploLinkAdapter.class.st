"
I'm a Spec adapter for `SpLinkPresenter`.
"
Class {
	#name : #SpToploLinkAdapter,
	#superclass : #SpToploLabelAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #testing }
SpToploLinkAdapter >> keepsClicks [

	^ true
]

{ #category : #initialization }
SpToploLinkAdapter >> subscribeToWidget [
	
	widget clickAction: model action
]

{ #category : #accessing }
SpToploLinkAdapter >> textColorIn: aStyle [

	^ (super textColorIn: aStyle) ifNil: [ self theme urlColor ]
]
