public interface Stack<E> {
    void push(E element);
    E pop();
    E top();
    int size();

    default boolean isEmpty() {
        return size() == 0;
    }
}
