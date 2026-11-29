package lumenaEJB;

import lumenaDAO.ServiceDAO;
import lumenaModel.Service;
import java.util.List;

public class ServiceEJB {

    private ServiceDAO serviceDAO = new ServiceDAO();

    // 1. Dynamic Search Logic for LandingPage
    public List<String> getUniqueServiceTypes() {
        return serviceDAO.getUniqueServiceTypes();
    }

    /**
     * NEW: Fetches services with ratings and review counts.
     * Handles both specific searches and "view all" requests.
     */
    public List<Service> getFilteredServices(String type, String location) {
        // You can add business logic here later, like:
        // if (location == null) { log.info("User is viewing all services"); }
        return serviceDAO.getDetailedServices(type, location);
    }

    // 2. CRUD Operations
    
    public void createService(Service service) {
        if (service.getFixedRate().doubleValue() < 0) {
            throw new IllegalArgumentException("Service rate cannot be negative.");
        }
        serviceDAO.create(service);
    }

    public Service getServiceByID(String id) {
        return serviceDAO.read(id);
    }

    public List<Service> getAllServices() {
        return serviceDAO.readAll();
    }

    public void updateService(Service service) {
        serviceDAO.update(service);
    }

    public void deleteService(String id) {
        serviceDAO.delete(id);
    }
}