from django.contrib import admin
from django.contrib.auth.models import Group
from django.contrib.auth.models import User

# Gereksiz olan Groups ve Users panellerini gizle
admin.site.unregister(Group)
admin.site.unregister(User)

# Site başlığını ve temayı özelleştir
admin.site.site_header = "🚀 DERSHANE SİSTEMİ YÖNETİM PANELİ"
admin.site.site_title = "Dershane Yönetim"
admin.site.index_title = "Dershane Kontrol Merkezi"
