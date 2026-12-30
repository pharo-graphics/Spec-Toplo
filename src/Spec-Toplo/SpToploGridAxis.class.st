"
I am the columns or the rows of a `SpToploGridLayout`: I find their sizes and their positions.

I need:
- `count`: the number of columns or rows
- `spacing`: the space between two of them
- `isHomogeneous`: true to give them all the same size
- `expandedIndexes`: those that share the room that the others leave
- `availableSize`: my whole size, or nil when it depends on the contents of the cells. Without it, nothing is expanded.

Then `computeSizes:` finds the sizes. The spans are intervals of indexes that start at 1.
"
Class {
	#name : #SpToploGridAxis,
	#superclass : #Object,
	#instVars : [
		'count',
		'spacing',
		'isHomogeneous',
		'expandedIndexes',
		'availableSize',
		'sizes'
	],
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #accessing }
SpToploGridAxis >> availableSize: aNumber [

	availableSize := aNumber
]

{ #category : #private }
SpToploGridAxis >> computeHomogeneousSizes [

	count = 0 ifTrue: [ ^ self ].
	sizes atAllPut: (availableSize ifNil: [ sizes max ] ifNotNil: [ availableSize - self totalSpacing // count max: 0 ])
]

{ #category : #computation }
SpToploGridAxis >> computeSizes: contentSizes [
	"Each association gives a span and the size of the contents of its cells."

	sizes := Array new: count withAll: 0.
	contentSizes select: [ :contentSize | contentSize key size = 1 ] thenDo: [ :contentSize | self enlarge: contentSize key to: contentSize value ].
	contentSizes reject: [ :contentSize | contentSize key size = 1 ] thenDo: [ :contentSize | self enlarge: contentSize key to: contentSize value ].

	isHomogeneous ifTrue: [ ^ self computeHomogeneousSizes ].
	availableSize ifNotNil: [ self expandSizes ]
]

{ #category : #accessing }
SpToploGridAxis >> count: aNumber [

	count := aNumber
]

{ #category : #private }
SpToploGridAxis >> enlarge: aSpan to: aSize [
	"The last cell takes what misses."

	| missingSize |
	missingSize := aSize - (self sizeOf: aSpan).
	missingSize > 0 ifTrue: [ sizes at: aSpan last put: (sizes at: aSpan last) + missingSize ]
]

{ #category : #private }
SpToploGridAxis >> expandSizes [
	"The sizes are whole pixels, and the last cells take what the division leaves."

	| remainingSize |
	expandedIndexes do: [ :index | sizes at: index put: 0 ].
	remainingSize := availableSize - self totalSize max: 0.
	expandedIndexes withIndexDo: [ :index :rank |
		| size |
		size := remainingSize // (expandedIndexes size - rank + 1).
		sizes at: index put: size.
		remainingSize := remainingSize - size ]
]

{ #category : #accessing }
SpToploGridAxis >> expandedIndexes: aCollection [

	expandedIndexes := aCollection
]

{ #category : #testing }
SpToploGridAxis >> ignoresContentsOf: aSpan [
	"Answer whether the size of these cells does not depend on their contents."

	^ availableSize isNotNil and: [ isHomogeneous or: [ expandedIndexes includesAny: aSpan ] ]
]

{ #category : #accessing }
SpToploGridAxis >> isHomogeneous: aBoolean [

	isHomogeneous := aBoolean
]

{ #category : #accessing }
SpToploGridAxis >> positionOf: aSpan [

	^ (sizes first: aSpan first - 1) sum: [ :size | size + spacing ]
]

{ #category : #accessing }
SpToploGridAxis >> sizeOf: aSpan [
	"Answer the size of these cells, with the spacing between them."

	^ (sizes copyFrom: aSpan first to: aSpan last) sum + (spacing * (aSpan size - 1))
]

{ #category : #accessing }
SpToploGridAxis >> spacing: aNumber [

	spacing := aNumber
]

{ #category : #accessing }
SpToploGridAxis >> totalSize [

	^ sizes sumNumbers + self totalSpacing
]

{ #category : #accessing }
SpToploGridAxis >> totalSpacing [

	^ spacing * (count - 1 max: 0)
]
