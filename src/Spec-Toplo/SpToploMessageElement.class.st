"
I show a message to the user for some seconds, in the bottom right corner of a window and above its content. The messages of a window are stacked.

`SpToploBackend>>#inform:action:` creates me and opens me with `SpToploMessageElement>>#openIn:`. A click on me evaluates the action and closes me.

## Variables

### Instance variables

- **action** (`BlockClosure`): what to do when the user clicks on the message.
- **closingTask** (`BlDelayedTaskAction`): closes the message after some seconds. It is set when the message opens.
- **label** (`ToLabel`): shows the text of the message.
"
Class {
	#name : #SpToploMessageElement,
	#superclass : #ToElement,
	#instVars : [
		'label',
		'action',
		'closingTask'
	],
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #accessing }
SpToploMessageElement >> action: aBlock [

	action := aBlock
]

{ #category : #'opening/closing' }
SpToploMessageElement >> close [
	"A space is not settled while a task waits in it, so the task is removed too."

	self dequeueTask: closingTask.
	self removeFromParent
]

{ #category : #initialization }
SpToploMessageElement >> displayDuration [
	"A long text takes more time to read."

	^ (2 + (self text size / 50)) seconds
]

{ #category : #initialization }
SpToploMessageElement >> initialize [

	super initialize.
	action := [ ].
	label := ToLabel new.
	label addTokenNamed: #'color-text' withValue: Color white.
	self
		layout: BlLinearLayout horizontal;
		fitContent;
		padding: (BlInsets horizontal: 12 vertical: 8);
		margin: (BlInsets all: 4);
		background: (Color black alpha: 0.8);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		addChild: label;
		addEventHandlerOn: BlClickEvent do: [ self performAction ]
]

{ #category : #private }
SpToploMessageElement >> messagesContainerIn: aBlElement [

	^ aBlElement childWithId: #messages ifNone: [
		  | container |
		  container := self newMessagesContainer.
		  aBlElement addChild: container.
		  container ]
]

{ #category : #'instance creation' }
SpToploMessageElement >> newMessagesContainer [

	^ BlElement new
		  id: #messages;
		  layout: BlLinearLayout vertical;
		  fitContent;
		  elevation: (BlRelativeElevation elevation: 100);
		  constraintsDo: [ :layoutConstraints |
			  layoutConstraints ignoreByLayout.
			  layoutConstraints ignored horizontal alignRight.
			  layoutConstraints ignored vertical alignBottom ];
		  yourself
]

{ #category : #'opening/closing' }
SpToploMessageElement >> openIn: aBlSpace [

	closingTask := BlDelayedTaskAction new
		               delay: self displayDuration;
		               action: [ self close ];
		               yourself.
	(self messagesContainerIn: aBlSpace root) addChild: self.
	self enqueueTask: closingTask
]

{ #category : #'event handling' }
SpToploMessageElement >> performAction [

	self close.
	action value
]

{ #category : #accessing }
SpToploMessageElement >> text [

	^ label text
]

{ #category : #accessing }
SpToploMessageElement >> text: aString [

	label text: aString
]
