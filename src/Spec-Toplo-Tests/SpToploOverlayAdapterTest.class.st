"
I test `SpToploOverlayAdapter`: the overlays that are removed from the layout of an open window, and the corners of the widgets.
"
Class {
	#name : #SpToploOverlayAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #tests }
SpToploOverlayAdapterTest >> testOverlayDoesNotCutTheCornersOfItsWidgets [

	| presenter |
	presenter := application instantiate: SpPresenter.
	presenter layout: (SpOverlayLayout new
		 child: presenter newLabel;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.

	self assert: (presenter adapter widget containsPoint: 0.5 @ 0.5)
]

{ #category : #tests }
SpToploOverlayAdapterTest >> testRemoveOverlayOfAnOpenPresenter [

	| presenter layout child first second |
	presenter := application instantiate: SpPresenter.
	child := presenter newLabel.
	first := presenter newButton.
	second := presenter newButton.
	layout := SpOverlayLayout new
		          child: child;
		          addOverlay: first;
		          addOverlay: second;
		          yourself.
	presenter layout: layout.
	presenter open.
	self waitUntilUIRedrawed.

	layout removeOverlay: first.
	self waitUntilUIRedrawed.

	self deny: first adapter widget isAttachedToSceneGraph.
	self assert: presenter adapter children equals: {
		second adapter widget.
		child adapter widget }
]
