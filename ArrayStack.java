import java.util.Arrays;
import java.util.NoSuchElementException;

public final class ArrayStack<E> implements Stack<E> {
    private final E[] elements;
    private int size;

    @SuppressWarnings("unchecked")
    public ArrayStack(int capacity) {
        if (capacity < 0) {
            throw new IllegalArgumentException("capacity must be nonnegative");
        }
        elements = (E[]) new Object[capacity];
    }

    @Override
    public void push(E element) {
        if (size == elements.length) {
            throw new IllegalStateException("stack is full");
        }
        elements[size++] = element;
    }

    @Override
    public E pop() {
        E element = top();
        elements[--size] = null;
        return element;
    }

    @Override
    public E top() {
        if (isEmpty()) {
            throw new NoSuchElementException("stack is empty");
        }
        return elements[size - 1];
    }

    @Override
    public int size() {
        return size;
    }

    @Override
    public String toString() {
        return Arrays.toString(Arrays.copyOf(elements, size));
    }
}
