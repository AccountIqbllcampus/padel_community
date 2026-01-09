<%@ page import="java.util.*, dao.ProdukDAO, model.Produk" %>

<%
    ProdukDAO dao = new ProdukDAO();
    List<Produk> list = dao.getAll();
%>

<div class="card shadow-sm">
    <div class="card-header bg-primary text-white">
        <h5 class="mb-0">? Data Produk</h5>
    </div>

    <div class="card-body">
        <p class="text-muted">
            Jumlah data: <strong><%= list.size() %></strong>
        </p>

        <div class="table-responsive">
            <table class="table table-bordered table-hover align-middle">
                <thead class="table-dark text-center">
                    <tr>
                        <th>No</th>
                        <th>Kode</th>
                        <th>Nama Produk</th>
                        <th>Harga</th>
                        <th>Stok</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (list.isEmpty()) {
                %>
                    <tr>
                        <td colspan="5" class="text-center text-danger">
                            Data produk belum ada
                        </td>
                    </tr>
                <%
                    } else {
                        int no = 1;
                        for (Produk p : list) {
                %>
                    <tr>
                        <td class="text-center"><%= no++ %></td>
                        <td><%= p.getKode() %></td>
                        <td><%= p.getNama() %></td>
                        <td class="text-end">
                            Rp <%= String.format("%,d", p.getHarga()).replace(',', '.') %>
                        </td>
                        <td class="text-center">
                            <span class="badge 
                                <%= p.getStok() > 5 ? "bg-success" : "bg-warning text-dark" %>">
                                <%= p.getStok() %>
                            </span>
                        </td>
                    </tr>
                <%
                        }
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</div>
