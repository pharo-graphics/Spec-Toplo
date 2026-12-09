Extension { #name : #ToLabelMultiLineInnerElement }

{ #category : #'*Spec-Toplo' }
ToLabelMultiLineInnerElement >> numberOfLines [

	^ self children sum: #numberOfLines
]
