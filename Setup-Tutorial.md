# Setup Tutorial

### Jalankan secara berurutan file script dengan penomoran paling kecil hingga paling besar:

Urutan eksekusi file:

1. `4_setup_dns_prab.sh` pada node `prab`
2. `4_Setup_dns_tedd.sh` pada node `tedd`
3. `5_set_nodes_domain.sh` pada node `prab`
4. `7_set_cname_webs.sh` pada node `prab`
5. `8_setup_reverse_prab.sh` pada node `prab`
6. `8_setup_reverse_tedd.sh` pada node `tedd`
7. `9_setup_vault.sh` pada node `obladi` dan `desmond`
8. `9_install_lynx.sh` pada node client `alpha, beta, gamma, delta, atau epsilon`
9. `10_setup_core.sh` pada node `oblada` dan `molly`
10. `11_setup_reverse_proxy_penny.sh` pada node `penny`
11. `11_setup_reverse_proxy_abbey.sh` pada node `abbey`
12. `11_test_obladi.sh` pada node `obladi`
13. `11_test_desmond.sh` pada node `desmond`
14. `11_test_oblada.sh` pada node `oblada`
15. `11_test_molly.sh` pada node `molly`