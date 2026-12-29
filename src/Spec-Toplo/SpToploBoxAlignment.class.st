"
I align the widgets of a `SpBoxLayout` as an alignment of Bloc does, except in a box that is too small for them: they start at its beginning then, so the first ones stay visible.

## Variables

### Instance variables

- **alignment** (`BlElementAlignment`): the alignment that I limit.
"
Class {
	#name : #SpToploBoxAlignment,
	#superclass : #BlElementAlignment,
	#instVars : [
		'alignment'
	],
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #'instance creation' }
SpToploBoxAlignment class >> on: aBlElementAlignment [

	^ self new
		  alignment: aBlElementAlignment;
		  yourself
]

{ #category : #accessing }
SpToploBoxAlignment >> alignment: aBlElementAlignment [

	alignment := aBlElementAlignment
]

{ #category : #accessing }
SpToploBoxAlignment >> directed: aBlLayoutDirection [

	^ self class on: (alignment directed: aBlLayoutDirection)
]

{ #category : #translation }
SpToploBoxAlignment >> translationOf: aBounds in: aContainerBounds [

	^ (alignment translationOf: aBounds in: aContainerBounds) max: 0 @ 0
]
