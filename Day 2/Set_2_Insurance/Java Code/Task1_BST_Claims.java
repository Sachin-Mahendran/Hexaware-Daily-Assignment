public class Task1_BST_Claims {
    static class Node { int id; Node left,right; Node(int id){this.id=id;} }
    static Node insert(Node n,int id) {
        if(n==null) return new Node(id);
        if(id<n.id) n.left=insert(n.left,id); else if(id>n.id) n.right=insert(n.right,id);
        return n;
    }
    static boolean search(Node n,int id) {
        if(n==null) return false; if(n.id==id) return true;
        return id<n.id ? search(n.left,id) : search(n.right,id);
    }
    static void in(Node n){if(n!=null){in(n.left);System.out.print(n.id+" ");in(n.right);}}
    static void pre(Node n){if(n!=null){System.out.print(n.id+" ");pre(n.left);pre(n.right);}}
    static void post(Node n){if(n!=null){post(n.left);post(n.right);System.out.print(n.id+" ");}}
    public static void main(String[] args) {
        int[] ids={105,102,110,101,104,108,115,103};
        Node root=null; for(int id:ids) root=insert(root,id);
        System.out.print("Inorder (sorted): "); in(root);
        System.out.print("\nPreorder: "); pre(root);
        System.out.print("\nPostorder: "); post(root);
        System.out.println("\nSearch claim 108: "+search(root,108));
        System.out.println("Search claim 999: "+search(root,999));
        System.out.println("Empty tree search: "+search(null,105));
    }
}