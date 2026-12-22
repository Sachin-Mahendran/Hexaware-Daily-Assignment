import java.util.*;
public class Task3_ClaimApprovalGraph {
    static List<String> shortestPath(Map<String,List<String>> g,String start,String end) {
        Queue<String> q=new LinkedList<>(); Map<String,String> parent=new HashMap<>();
        q.add(start); parent.put(start,null);
        while(!q.isEmpty()) {
            String v=q.remove(); if(v.equals(end)) break;
            for(String n:g.getOrDefault(v,new ArrayList<>())) if(!parent.containsKey(n)) {
                parent.put(n,v); q.add(n);
            }
        }
        if(!parent.containsKey(end)) return new ArrayList<>();
        List<String> path=new ArrayList<>();
        for(String at=end;at!=null;at=parent.get(at)) path.add(at);
        Collections.reverse(path); return path;
    }
    static boolean hasCycle(Map<String,List<String>> g,String v,Set<String> visiting,Set<String> done) {
        if(visiting.contains(v)) return true; if(done.contains(v)) return false;
        visiting.add(v);
        for(String n:g.getOrDefault(v,new ArrayList<>())) if(hasCycle(g,n,visiting,done)) return true;
        visiting.remove(v); done.add(v); return false;
    }
    public static void main(String[] args) {
        Map<String,List<String>> g=new LinkedHashMap<>();
        g.put("Registration",Arrays.asList("Assessment"));
        g.put("Assessment",Arrays.asList("Surveyor","Settlement"));
        g.put("Surveyor",Arrays.asList("Settlement"));
        g.put("Settlement",new ArrayList<>());
        System.out.println("Shortest path: "+shortestPath(g,"Registration","Settlement"));
        boolean cycle=false; Set<String> visiting=new HashSet<>(),done=new HashSet<>();
        for(String v:g.keySet()) if(hasCycle(g,v,visiting,done)){cycle=true;break;}
        System.out.println("Cycle in approval stages: "+cycle);
        g.get("Settlement").add("Registration");
        visiting.clear();done.clear();cycle=false;
        for(String v:g.keySet()) if(hasCycle(g,v,visiting,done)){cycle=true;break;}
        System.out.println("Cycle after adding Settlement -> Registration: "+cycle);
    }
}