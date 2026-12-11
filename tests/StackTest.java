import java.util.List;
import java.util.NoSuchElementException;

public final class StackTest {
    private static void check(boolean condition) {
        if (!condition) {
            throw new AssertionError("stack invariant failed");
        }
    }

    private static void expect(Class<? extends RuntimeException> expected, Runnable action) {
        try {
            action.run();
        } catch (RuntimeException failure) {
            if (expected.isInstance(failure)) {
                return;
            }
            throw failure;
        }
        throw new AssertionError("expected " + expected.getSimpleName());
    }

    public static void main(String[] args) {
        for (Stack<Integer> stack : List.of(new ArrayStack<Integer>(2), new LinkedStack<Integer>())) {
            expect(NoSuchElementException.class, stack::pop);
            expect(NoSuchElementException.class, stack::top);
            stack.push(42);
            stack.push(null);
            check(stack.size() == 2 && stack.top() == null);
            check("[42, null]".equals(stack.toString()));
            check(stack.pop() == null && stack.pop() == 42 && stack.isEmpty());
        }

        ArrayStack<Integer> fixed = new ArrayStack<>(1);
        fixed.push(42);
        expect(IllegalStateException.class, () -> fixed.push(10));
        check(fixed.pop() == 42);
        expect(IllegalStateException.class, () -> new ArrayStack<>(0).push(10));
        expect(IllegalArgumentException.class, () -> new ArrayStack<>(-1));
        System.out.println("Java stack checks passed");
    }
}
