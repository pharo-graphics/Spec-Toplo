Extension { #name : #SpToploTreeColumnViewAdapter }

{ #category : #'*Spec-Toplo-Backend-Tests' }
SpToploTreeColumnViewAdapter >> expandRowAt: anInteger [
	"Expand the row at the index in the tree, as a click on its expand arrow does."

	(self widget dataSource at: anInteger) expand
]

{ #category : #'*Spec-Toplo-Backend-Tests' }
SpToploTreeColumnViewAdapter >> isRowMorphExpandableAt: anInteger [

	(self model application propertyAt: #testBackend) waitUntilUIRedrawed.
	^ (((self widget list nodeContainers at: anInteger) childWithId: #'start-container') childWithId: #arrowButton)
		  childWithId: #unknown
		  ifFound: [ ^ false ]
		  ifNone: [ ^ true ]
]

{ #category : #'*Spec-Toplo-Backend-Tests' }
SpToploTreeColumnViewAdapter >> sortByColumn: aColumn [
	"Click on the sort arrow in the header of the column. I do not use the event simulator, because two quick calls would make a double click."

	| headerCell |
	(self model application propertyAt: #testBackend) waitUntilUIRedrawed.
	headerCell := self widget header nodeContainer middleContainer children at: (self model columns indexOf: aColumn).
	(headerCell endContainer childWithId: #sorterContainer) firstChild dispatchEvent: (BlPrimaryClickEvent new button: BlMouseButton primary).
	(self model application propertyAt: #testBackend) waitUntilUIRedrawed
]
