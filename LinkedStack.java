import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.NoSuchElementException;

public final class LinkedStack<E> implements Stack<E> {
    private static final class Node<E> {
        private final E element;
        private final Node<E> next;

        private Node(E element, Node<E> next) {
            this.element = element;
            this.next = next;
        }
    }

    private int size;
    private Node<E> head;

    @Override
    public void push(E element) {
        head = new Node<>(element, head);
        size++;
    }

    @Override
    public E pop() {
        E element = top();
        head = head.next;
        size--;
        return element;
    }

    @Override
    public E top() {
        if (head == null) {
            throw new NoSuchElementException("stack is empty");
        }
        return head.element;
    }

    @Override
    public int size() {
        return size;
    }

    @Override
    public String toString() {
        List<E> elements = new ArrayList<>(size);
        for (Node<E> node = head; node != null; node = node.next) {
            elements.add(node.element);
        }
        Collections.reverse(elements);
        return elements.toString();
    }
}
