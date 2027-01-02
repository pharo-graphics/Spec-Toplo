"
I'm a Spec adapter for layouts that have direction.
"
Class {
	#name : #SpToploDirectionableLayoutAdapter,
	#superclass : #SpToploLayoutAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'instance creation' }
SpToploDirectionableLayoutAdapter >> newHorizontalPane [

	^ SpToploPane new
		  layout: SpToploRowLayout horizontal;
		  matchParent;
		  yourself
]

{ #category : #'instance creation' }
SpToploDirectionableLayoutAdapter >> newToploWidget [
	"Answer the new Toplo widget."

	^ layout direction newWidgetOn: self
]

{ #category : #'instance creation' }
SpToploDirectionableLayoutAdapter >> newVerticalPane [

	^ SpToploPane vertical
		  matchParent;
		  yourself
]
