"
I am the pane of the layouts of Spec.
I have straight corners, whereas a `ToPane` has round ones that cut the corners of the widgets it contains.
A pane that has its own token `#'border-radius'` keeps the radius of this token.
"
Class {
	#name : #SpToploPane,
	#superclass : #ToPane,
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #skin }
SpToploPane >> installRawStyle [

	super installRawStyle.
	self tokenPropertyMapDo: [ :tokens | (tokens propertyNamed: #'border-radius') ifNotNil: [ ^ self ] ].
	self geometry: BlRectangleGeometry new
]
