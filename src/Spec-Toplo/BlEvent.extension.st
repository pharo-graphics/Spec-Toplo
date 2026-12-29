Extension { #name : #BlEvent }

{ #category : #'*Spec-Toplo' }
BlEvent >> wasHandled [
	"Answer whether the handlers of a presenter received me. My target remembers it, because an event has no place for it.
	A handled event is not consumed: the widgets still react to it."

	^ (target userData at: #specHandledEvents ifAbsent: [ ^ false ]) includes: self
]

{ #category : #'*Spec-Toplo' }
BlEvent >> wasHandled: aBoolean [
	"As with the events of Morphic, a handler of a presenter sends this message with false so that the owner of the presenter receives the event too.
	The set is weak, because an event keeps its window. It can have several events: the handler of a key can move the focus."

	| handledEvents |
	handledEvents := target userData at: #specHandledEvents ifAbsentPut: [ WeakSet new ].
	aBoolean ifTrue: [ handledEvents add: self ] ifFalse: [ handledEvents remove: self ifAbsent: [ ] ]
]
