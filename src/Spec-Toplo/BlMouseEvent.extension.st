Extension { #name : #BlMouseEvent }

{ #category : #'*Spec-Toplo' }
BlMouseEvent >> isPrimaryButton [
	"The name of #primaryButtonPressed in the events of Morphic"

	^ self primaryButtonPressed
]
