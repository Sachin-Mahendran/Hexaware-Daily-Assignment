import java.util.ArrayDeque;
import java.util.Queue;

class StackQueueDemo {
    static class MyStack {
        int[] a=new int[10]; int top=-1;
        void push(int x){a[++top]=x;}
        int pop(){return a[top--];}
    }
    static class MyQueue {
        int[] a=new int[10]; int front=0,rear=0;
        void add(int x){a[rear++]=x;}
        int remove(){return a[front++];}
    }
    public static void main(String[] args) {
        MyStack ownStack=new MyStack(); ownStack.push(101); ownStack.push(102);
        System.out.println("Own stack undo order: "+ownStack.pop());
        MyQueue ownQueue=new MyQueue(); ownQueue.add(201); ownQueue.add(202);
        System.out.println("Own queue dispatch order: "+ownQueue.remove());
        ArrayDeque<Integer> builtStack=new ArrayDeque<>();
        builtStack.push(101); builtStack.push(102);
        System.out.println("Built-in stack undo order: "+builtStack.pop());
        Queue<Integer> builtQueue=new ArrayDeque<>();
        builtQueue.add(201); builtQueue.add(202);
        System.out.println("Built-in queue dispatch order: "+builtQueue.remove());
        System.out.println("Both versions follow LIFO for stack and FIFO for queue.");
    }
}
