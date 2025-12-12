import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class ListPaketScreen extends StatefulWidget {
  @override
  _ListPaketScreenState createState() => _ListPaketScreenState();
}

class _ListPaketScreenState extends State<ListPaketScreen> {
  List<dynamic> paketList = [];
  bool loading = true;

  final Dio _dio = Dio(BaseOptions(
    baseUrl: "https://your-api.example.com/api", // GANTI URL BRO
    connectTimeout: Duration(milliseconds: 10000),
    receiveTimeout: Duration(milliseconds: 10000),
  ));

  Future<void> fetchPaket() async {
    try {
      setState(() => loading = true);

      final resp = await _dio.get("/paket/");

      if (resp.statusCode == 200) {
        setState(() {
          paketList = resp.data["results"] ?? resp.data ?? [];
          loading = false;
        });
      }
    } catch (e) {
      print("Error fetch paket: $e");
      setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchPaket();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Daftar Paket Umroh"),
      ),

      body: RefreshIndicator(
        onRefresh: fetchPaket,
        child: loading
            ? _buildLoadingShimmer()
            : paketList.isEmpty
                ? Center(child: Text("Belum ada paket"))
                : ListView.builder(
                    padding: EdgeInsets.all(12),
                    itemCount: paketList.length,
                    itemBuilder: (context, i) {
                      final p = paketList[i];

                      return GestureDetector(
                        onTap: () {
                          // TODO → bikin detail
                          print("Klik paket id: ${p['id']}");
                        },
                        child: Container(
                          margin: EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // GAMBAR
                              ClipRRect(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                                child: p["gambar"] == null
                                    ? Container(
                                        height: 160,
                                        color: Colors.grey.shade300,
                                        child: Center(
                                          child: Icon(Icons.image_not_supported, size: 50),
                                        ),
                                      )
                                    : Image.network(
                                        p["gambar"],
                                        height: 160,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                              ),

                              Padding(
                                padding: EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p["nama_paket"] ?? "Tanpa Nama",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 5),

                                    Text(
                                      p["deskripsi"] ?? "-",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.black54),
                                    ),
                                    SizedBox(height: 8),

                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Rp ${p["harga"] ?? "0"}",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green.shade700,
                                          ),
                                        ),
                                        Text(
                                          p["tanggal_keberangkatan"] ?? "",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.blueGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }

  // ==========================================================
  // SKELETON LOADING
  // ==========================================================
  Widget _buildLoadingShimmer() {
    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          height: 220,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(14),
          ),
        );
      },
    );
  }
}
