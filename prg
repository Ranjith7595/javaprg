import java.util.*;

public class OKRAppMain {

    // ====================== Employee Class ==========================
    static class Employee {
        protected int empId;
        protected String name;
        protected String role;
        protected String dept;
        protected Employee reviewer;
        protected List<Objective> objectives = new ArrayList<>();
        protected double finalRating;

        public Employee(int empId, String name, String role, String dept, Employee reviewer) {
            this.empId = empId;
            this.name = name;
            this.role = role;
            this.dept = dept;
            this.reviewer = reviewer;
        }

        // Methods
        public void addObjective(Objective obj) { objectives.add(obj); }
        public List<Objective> getObjectives() { return objectives; }
        public int getEmpId() { return empId; }
        public String getName() { return name; }
        public String getDept() { return dept; }

        // Overridable method
        public double finalRating() {
            double total = 0, weight = 0;
            for (Objective o : objectives) {
                total += o.getScore() * o.getWeightage();
                weight += o.getWeightage();
            }
            this.finalRating = (weight == 0) ? 0 : total / weight;
            return finalRating;
        }

        @Override
        public String toString() {
            return empId + " - " + name + " (" + role + ", " + dept + ")";
        }
    }

    // ====================== Manager (Inheritance + Override) ==========================
    static class Manager extends Employee {
        public Manager(int empId, String name, String role, String dept, Employee reviewer) {
            super(empId, name, role, dept, reviewer);
        }

        @Override
        public double finalRating() {
            double baseRating = super.finalRating();
            return Math.min(5.0, baseRating + 0.5); // Leadership bonus
        }

        public void approveReview(Employee emp) {
            System.out.println("Manager " + this.name + " approved review of " + emp.name);
        }
    }

    // ====================== Objective ==========================
    static class Objective {
        private int objId;
        private String title;
        private String description;
        private double weightage;
        private String status;
        private List<KeyResult> keyResults = new ArrayList<>();

        public Objective(int objId, String title, String description, double weightage, String status) {
            this.objId = objId;
            this.title = title;
            this.description = description;
            this.weightage = weightage;
            this.status = status;
        }

        // Methods
        public void addKeyResult(KeyResult kr) { keyResults.add(kr); }
        public double getWeightage() { return weightage; }
        public List<KeyResult> getKeyResults() { return keyResults; }

        public double getScore() {
            double sum = 0;
            for (KeyResult kr : keyResults) sum += kr.getProgress();
            return keyResults.size() == 0 ? 0 : sum / keyResults.size();
        }

        @Override
        public String toString() {
            return "Objective: " + title + " (" + status + ")";
        }
    }

    // ====================== KeyResult (Overloading) ==========================
    static class KeyResult {
        private int krId;
        private int objectiveId;
        private String metric;
        private double target;
        private double progress;

        public KeyResult(int krId, int objectiveId, String metric, double target) {
            this.krId = krId;
            this.objectiveId = objectiveId;
            this.metric = metric;
            this.target = target;
            this.progress = 0;
        }

        // Method overloading
        public void updateProgress(double progressValue) {
            this.progress = Math.min(progressValue, target);
        }
        public void updateProgressByPercent(double percent) {
            this.progress = Math.min((percent / 100) * target, target);
        }

        public double getProgress() {
            return (progress / target) * 5.0; // scale to 5 rating
        }

        @Override
        public String toString() {
            return "KR: " + metric + " | Target=" + target + " | Progress=" + progress;
        }
    }

    // ====================== ReviewService ==========================
    static class ReviewService {
        private Map<String, List<Employee>> deptRatings = new HashMap<>();

        public void consolidateRatings(Employee emp) {
            emp.finalRating(); // compute
            deptRatings.putIfAbsent(emp.getDept(), new ArrayList<>());
            deptRatings.get(emp.getDept()).add(emp);
        }

        public void printEmployeeScorecard(Employee emp) {
            System.out.println("\nScorecard for: " + emp);
            for (Objective obj : emp.getObjectives()) {
                System.out.println(obj);
                for (KeyResult kr : obj.getKeyResults()) {
                    System.out.println("   " + kr);
                }
            }
            System.out.println("Final Rating: " + emp.finalRating() + " / 5.0");
        }

        public void printDeptRatings() {
            System.out.println("\nDepartment-wise Ratings:");
            for (String dept : deptRatings.keySet()) {
                System.out.print(dept + ": ");
                for (Employee e : deptRatings.get(dept)) {
                    System.out.print(e.getName() + " (" + e.finalRating() + "), ");
                }
                System.out.println();
            }
        }
    }

    // ====================== Main Method ==========================
    public static void main(String[] args) {
        ReviewService service = new ReviewService();

        // Employees
        Manager mgr = new Manager(1, "Alice", "Manager", "Engineering", null);
        Employee emp1 = new Employee(2, "Bob", "Developer", "Engineering", mgr);
        Employee emp2 = new Employee(3, "Carol", "Developer", "Engineering", mgr);

        // Objectives
        Objective o1 = new Objective(101, "Improve Code Quality", "Reduce bugs", 0.6, "Ongoing");
        Objective o2 = new Objective(102, "Increase Feature Delivery", "Ship faster", 0.4, "Ongoing");

        // Key Results
        KeyResult kr1 = new KeyResult(201, 101, "Reduce production bugs", 50);
        kr1.updateProgress(30);
        KeyResult kr2 = new KeyResult(202, 101, "Increase code coverage", 80);
        kr2.updateProgressByPercent(60);
        KeyResult kr3 = new KeyResult(203, 102, "Features delivered", 10);
        kr3.updateProgress(7);

        // Assign
        o1.addKeyResult(kr1);
        o1.addKeyResult(kr2);
        o2.addKeyResult(kr3);
        emp1.addObjective(o1);
        emp1.addObjective(o2);

        // Reviews
        service.consolidateRatings(emp1);
        service.consolidateRatings(emp2);
        service.consolidateRatings(mgr);
        mgr.approveReview(emp1);

        // Reports
        service.printEmployeeScorecard(emp1);
        service.printEmployeeScorecard(emp2);
        service.printEmployeeScorecard(mgr);
        service.printDeptRatings();
    }
}
