/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package manager;

import dao.BookingDAO;
import model.Booking;
import java.util.List;

public class BookingManager {

    private BookingDAO bookingDAO;

    public BookingManager() {
        this.bookingDAO = new BookingDAO();
    }

    // Add new booking
    public boolean addBooking(Booking booking) {
        return bookingDAO.createBooking(booking);
    }

    // Get user's bookings (untuk session isolation)
    public List<Booking> getUserBookings(int userId) {
        return bookingDAO.getBookingsByUserId(userId);
    }

    // Update booking status
    public boolean updateStatus(int bookingId, String status) {
        return bookingDAO.updateBookingStatus(bookingId, status);
    }

    // Cancel booking
    public boolean cancelBooking(int bookingId) {
        return bookingDAO.updateBookingStatus(bookingId, "CANCELLED");
    }

    // Confirm booking
    public boolean confirmBooking(int bookingId) {
        return bookingDAO.updateBookingStatus(bookingId, "CONFIRMED");
    }

    // Delete booking
    public boolean deleteBooking(int bookingId) {
        return bookingDAO.deleteBooking(bookingId);
    }

    // FITUR TAMBAHAN: Get bookings with pagination
    public List<Booking> getUserBookingsWithPagination(int userId, int page, int pageSize) {
        return bookingDAO.getBookingsByUserIdWithPagination(userId, page, pageSize);
    }

    // FITUR TAMBAHAN: Get total pages for pagination
    public int getTotalPages(int userId, int pageSize) {
        int totalBookings = bookingDAO.countBookingsByUserId(userId);
        return (int) Math.ceil((double) totalBookings / pageSize);
    }
}
