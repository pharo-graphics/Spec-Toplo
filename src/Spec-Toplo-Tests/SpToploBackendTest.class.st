Class {
	#name : #SpToploBackendTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'presenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #running }
SpToploBackendTest >> inNextPulseDo: aBlock [
	"A window is settled only when its messages are closed, so the messages must be checked and closed before waiting for it."

	presenter adapter widgetSpace deferAndSettle: aBlock
]

{ #category : #accessing }
SpToploBackendTest >> messages [
	"Answer the messages shown in the window."

	^ (presenter adapter widgetSpace root childWithId: #messages ifNone: [ ^ #(  ) ]) children asArray
]

{ #category : #running }
SpToploBackendTest >> setUp [

	super setUp.
	presenter := SpLabelPresenter newApplication: application.
	presenter open.
	self waitUntilUIRedrawed
]

{ #category : #tests }
SpToploBackendTest >> testClickOnAMessageEvaluatesItsActionAndClosesIt [

	| isClicked |
	isClicked := false.
	application inform: 'Hello' action: [ isClicked := true ].
	self inNextPulseDo: [ self messages first performAction ].
	self assert: isClicked.
	self assertEmpty: self messages
]

{ #category : #tests }
SpToploBackendTest >> testInformShowsAMessageInTheWindow [

	| texts |
	application inform: 'First'.
	application inform: 'Second'.
	self inNextPulseDo: [
		texts := self messages collect: [ :message | message text asString ].
		self messages do: [ :message | message close ] ].
	self assert: texts equals: #( 'First' 'Second' )
]
