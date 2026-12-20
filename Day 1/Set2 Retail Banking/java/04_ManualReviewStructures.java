import java.util.*;

class ManualReviewStructures {
    static class MyQueue {
        int[] a=new int[10];int front=0,rear=0;
        void add(int x){a[rear++]=x;} int remove(){return a[front++];}
    }
    static class MyStack {
        int[] a=new int[10];int top=-1;
        void push(int x){a[++top]=x;} int pop(){return a[top--];}
    }
    public static void main(String[] args) {
        MyQueue q=new MyQueue();q.add(301);q.add(302);
        System.out.println("Own review queue first: "+q.remove());
        MyStack s=new MyStack();s.push(10);s.push(20);
        System.out.println("Own adjustment stack last: "+s.pop());
        Queue<Integer> queue=new ArrayDeque<>();queue.add(301);queue.add(302);
        Deque<Integer> stack=new ArrayDeque<>();stack.push(10);stack.push(20);
        System.out.println("Library queue first: "+queue.remove());
        System.out.println("Library stack last: "+stack.pop());
    }
}
