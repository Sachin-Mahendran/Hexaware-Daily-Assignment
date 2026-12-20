class WalkInStructures {
    static class MyQueue {int[] a=new int[10];int f=0,r=0;void add(int x){a[r++]=x;}int remove(){return a[f++];}}
    static class MyStack {int[] a=new int[10];int top=-1;void push(int x){a[++top]=x;}int pop(){return a[top--];}}
    public static void main(String[] args) {
        MyQueue q=new MyQueue();q.add(1);q.add(2);System.out.println("Next walk-in token: "+q.remove());
        MyStack s=new MyStack();s.push(101);s.push(102);System.out.println("Most recently viewed patient: "+s.pop());
    }
}
