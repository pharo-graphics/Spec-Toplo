Extension { #name : #SpApplicationConfiguration }

{ #category : #'*Spec-Toplo' }
SpApplicationConfiguration >> styleSheet [
	"The configurations that keep no style sheet use the default one"

	^ SpStyle defaultStyleSheet
]
