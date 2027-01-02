"
I am the layout of the widgets that scroll their content, such as a text.
When the parent of my element does not choose its height, the element takes my default height instead of the height of its content, as the widgets of Morphic do.
"
Class {
	#name : #SpToploDefaultHeightLayout,
	#superclass : #BlLinearLayout,
	#instVars : [
		'defaultHeight'
	],
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #'instance creation' }
SpToploDefaultHeightLayout class >> defaultHeight: aNumber [

	^ self vertical
		  defaultHeight: aNumber;
		  yourself
]

{ #category : #accessing }
SpToploDefaultHeightLayout >> defaultHeight: aNumber [

	defaultHeight := aNumber
]

{ #category : #measure }
SpToploDefaultHeightLayout >> measure: anElement with: anExtentSpec [

	super measure: anElement with: (anExtentSpec heightSpec isExact
		 ifTrue: [ anExtentSpec ]
		 ifFalse: [ BlExtentMeasurementSpec widthSpec: anExtentSpec widthSpec heightSpec: (BlMeasurementSpec exact: defaultHeight) ])
]
