class ServiceCategoryHelper {

  static String getCategory(String service){

    switch(service){

      case "Plumber":
      case "Electrician":
      case "Carpenter":
      case "General Repair":
        return "HOME & DAILY SERVICES";

      case "Server / Catering Staff":
      case "Chef / Cook":
      case "Tent House":
      case "Chairs & Tables":
      case "Sound System":
        return "FOOD & EVENTS";

      case "School Tuition (1–10)":
      case "Inter / Degree Tuition":
      case "Competitive Coaching":
      case "Home Tuition":
      case "Computer Basics":
      case "Spoken English":
      case "Tailoring":
      case "Electrician Training":
        return "EDUCATION & SKILL SUPPORT";

      case "Farm Labour":
      case "Tractor Booking":
      case "Sprayer":
      case "Thresher":
      case "Veterinary Services":
      case "Cow / Buffalo Caretaker":
        return "AGRICULTURE & RURAL SUPPORT";

      case "Goods Transport":
      case "Local Delivery Boy":
      case "Village Auto / Tractor Transport":
        return "TRANSPORT & DELIVERY";

      default:
        return "HOME & DAILY SERVICES";
    }

  }
}