Extension { #name : #BlKeyboardEvent }

{ #category : #'*Spec-Toplo' }
BlKeyboardEvent >> keyCharacter [
	"Answer the character of my key without its modifiers, as the events of Morphic do: $a for shift + A. It is the null character for a key without character.
	The table has the control characters, such as the arrows. The value of the other keys with a character is the code point of its uppercase."

	^ KeyboardKey keyFromCharacterTable keyAtValue: key ifAbsent: [ key value < 256 ifTrue: [ (Character value: key value) asLowercase ] ifFalse: [ Character null ] ]
]

{ #category : #'*Spec-Toplo' }
BlKeyboardEvent >> keyValue [

	^ self keyCharacter asInteger
]
