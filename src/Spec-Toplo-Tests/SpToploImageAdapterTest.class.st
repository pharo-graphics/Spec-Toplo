"
I check how `SpImagePresenter` shows its image with Toplo: at its own size, or scaled to fit when it is auto-scaled.
"
Class {
	#name : #SpToploImageAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'presenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploImageAdapterTest >> formOf: aColor [

	^ (Form extent: 1000 @ 500 depth: 32)
		  fillColor: aColor;
		  yourself
]

{ #category : #helpers }
SpToploImageAdapterTest >> openIn: aBoxLayout [
	"Open a window with the image, which does not take the free space of the box."

	aBoxLayout add: presenter expand: false.
	self openInWindow: ((SpPresenter newApplication: application)
		 layout: aBoxLayout;
		 yourself)
]

{ #category : #helpers }
SpToploImageAdapterTest >> openInWindow: aPresenter [

	aPresenter asWindow
		initialExtent: 300 @ 300;
		open.
	self waitUntilUIRedrawed
]

{ #category : #running }
SpToploImageAdapterTest >> setUp [

	super setUp.
	presenter := (SpImagePresenter newApplication: application)
		             image: (self formOf: Color red);
		             yourself
]

{ #category : #helpers }
SpToploImageAdapterTest >> shownExtent [
	"Answer the extent of the picture in the window, with the part that does not fit in it."

	^ backend extentShownByImage: presenter adapter
]

{ #category : #tests }
SpToploImageAdapterTest >> testAutoScaledImageFitsTheWindow [

	presenter
		autoScale: true;
		help: 'A wide image'.
	self openInWindow: presenter.
	self assert: presenter adapter hasImageAutoscaled.
	self assert: presenter adapter image extent equals: 1000 @ 500.
	self assert: self shownExtent equals: 300 @ 150
]

{ #category : #tests }
SpToploImageAdapterTest >> testAutoScaledImageThatDoesNotExpandIsVisible [

	presenter autoScale: true.
	self openIn: SpBoxLayout newTopToBottom.
	self assert: self shownExtent equals: 300 @ 150.
	self assert: presenter adapter widget extent equals: 300 @ 150
]

{ #category : #tests }
SpToploImageAdapterTest >> testAutoScaledImageThatDoesNotExpandIsVisibleInARow [
	"The image takes the height of the row, and the width that its proportions need."

	presenter autoScale: true.
	self openIn: SpBoxLayout newLeftToRight.
	self assert: self shownExtent equals: 600 @ 300.
	self assert: presenter adapter widget extent equals: 600 @ 300
]

{ #category : #tests }
SpToploImageAdapterTest >> testChangingTheImageAfterDisablingAutoScale [

	presenter autoScale: true.
	self openInWindow: presenter.
	presenter
		autoScale: false;
		image: (self formOf: Color blue).
	self waitUntilUIRedrawed.
	self assert: (presenter adapter image colorAt: 1 @ 1) equals: Color blue
]

{ #category : #tests }
SpToploImageAdapterTest >> testChangingTheImageAfterEnablingAutoScale [

	self openInWindow: presenter.
	presenter
		autoScale: true;
		image: (self formOf: Color blue).
	self waitUntilUIRedrawed.
	self assert: (presenter adapter image colorAt: 1 @ 1) equals: Color blue
]

{ #category : #tests }
SpToploImageAdapterTest >> testImageThatIsNotAutoScaledKeepsItsSize [

	self openInWindow: presenter.
	self deny: presenter adapter hasImageAutoscaled.
	self assert: self shownExtent equals: 1000 @ 500
]
