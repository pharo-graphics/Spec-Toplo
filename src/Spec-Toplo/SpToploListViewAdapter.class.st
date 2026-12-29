"
I'm a Spec adapter for `SpListPresenter`.
"
Class {
	#name : #SpToploListViewAdapter,
	#superclass : #SpToploAbstractListAdapter,
	#traits : 'SpToploTWithEmbeddedListItem',
	#classTraits : 'SpToploTWithEmbeddedListItem classTrait',
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #enumerating }
SpToploListViewAdapter >> traversePresentersDo: aFullBlockClosure excluding: aCollection [ 
	self flag: #toImplement
]
