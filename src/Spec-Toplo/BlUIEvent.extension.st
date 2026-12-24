Extension { #name : #BlUIEvent }

{ #category : #'*Spec-Toplo' }
BlUIEvent >> anyModifierKeyPressed [
	"As with Morphic, shift does not count"

	^ modifiers isCmd or: [ modifiers isCtrl or: [ modifiers isAlt ] ]
]
