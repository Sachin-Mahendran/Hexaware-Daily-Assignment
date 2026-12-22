public class Task1_BST_Categories {
    static class Node {
        String value; Node left, right;
        Node(String value) { this.value = value; }
    }
    static Node root;
    static Node insert(Node node, String value) {
        if (node == null) return new Node(value);
        if (value.compareToIgnoreCase(node.value) < 0) node.left = insert(node.left, value);
        else if (value.compareToIgnoreCase(node.value) > 0) node.right = insert(node.right, value);
        return node;
    }
    static boolean search(Node node, String value) {
        if (node == null) return false;
        if (node.value.equalsIgnoreCase(value)) return true;
        return value.compareToIgnoreCase(node.value) < 0
                ? search(node.left, value) : search(node.right, value);
    }
    static void inorder(Node n) { if (n != null) { inorder(n.left); System.out.print(n.value+" "); inorder(n.right); } }
    static void preorder(Node n) { if (n != null) { System.out.print(n.value+" "); preorder(n.left); preorder(n.right); } }
    static void postorder(Node n) { if (n != null) { postorder(n.left); postorder(n.right); System.out.print(n.value+" "); } }
    public static void main(String[] args) {
        String[] categories = {"Electronics","Books","Clothing","Home","Beauty","Sports","Toys",
            "Groceries","Furniture","Mobiles","Laptops","Shoes","Watches","Kitchen","Gaming"};
        for (String c : categories) root = insert(root, c);
        System.out.println("15 product categories inserted.");
        System.out.print("Inorder: "); inorder(root);
        System.out.print("\nPreorder: "); preorder(root);
        System.out.print("\nPostorder: "); postorder(root);
        System.out.println("\nSearch 'Laptops': " + (search(root, "Laptops") ? "Found" : "Not found"));
        System.out.println("Search 'Medicine': " + (search(root, "Medicine") ? "Found" : "Not found"));
    }
}