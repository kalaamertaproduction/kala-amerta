// Fungsi server Vercel: kirim bukti pemesanan ke pemesan + admin lewat Resend (tanpa login pemesan).
const esc=s=>String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
module.exports=async(req,res)=>{
  if(req.method!=="POST")return res.status(405).json({error:"Method not allowed"});
  const {SUPABASE_URL,SUPABASE_ANON_KEY,RESEND_API_KEY,FROM_EMAIL,ADMIN_EMAIL}=process.env;
  const id=req.body&&req.body.id;
  if(!id||!UUID.test(id))return res.status(400).json({error:"ID tidak valid"});
  const h={apikey:SUPABASE_ANON_KEY,"Content-Type":"application/json"};
  try{
    // ID booking berupa UUID acak (tidak bisa ditebak); fungsi ambil_booking hanya mengembalikan satu baris.
    const rb=await fetch(`${SUPABASE_URL}/rest/v1/rpc/ambil_booking`,{method:"POST",headers:h,body:JSON.stringify({p_id:id})});
    if(!rb.ok)return res.status(502).json({error:"Supabase: "+(await rb.text())});
    const [b]=await rb.json();
    if(!b)return res.status(404).json({error:"Booking tidak ditemukan"});
    const [s]=await (await fetch(`${SUPABASE_URL}/rest/v1/pengaturan?select=*&limit=1`,{headers:h})).json();
    const d=b.detail||{},j=(a,f)=>(a||[]).map(f).join("; "),sv=x=>x.s+": "+x.v;
    const wa=(d.whatsapp&&d.whatsapp.length)?j(d.whatsapp,sv):b.whatsapp;
    const extra=[["Instagram",j(d.instagram,sv)],["Dresscode",d.dresscode],["Venue",d.venue],["Detail alamat",d.alamat_detail],["Nama Sapaan",j(d.sapaan,sv)],["Tempat Lahir",j(d.tempat_lahir,sv)],["Orang Tua",j(d.orang_tua,x=>x.s+" ("+x.p+"): "+x.v)],["Anak Ke",j(d.anak_ke,sv)]].filter(r=>r[1]);
    const rows=[["Tanggal Acara",b.tanggal_acara],["Nama Lengkap Pemesan",b.nama],["No. WhatsApp",wa],["Email",b.email],["Alamat Resepsi",`${b.kelurahan}, ${b.kecamatan}, ${b.kabupaten}`],...extra,["Paket",b.paket],["Pembayaran",b.metode_bayar+(b.bank&&b.bank!=="-"?" - "+b.bank:"")]];
    const html=`<div style="font-family:Arial,sans-serif;max-width:560px;margin:auto;color:#2f3a2a"><div style="text-align:center">${s&&s.logo_url?`<img src="${esc(s.logo_url)}" height="80">`:""}<h2 style="color:#5b6f4e">${esc((s&&s.nama_usaha)||"Kala Amerta Production")}</h2><p>Bukti Pemesanan</p></div><table width="100%" cellpadding="8" style="border-collapse:collapse">${rows.map(r=>`<tr><td style="border-bottom:1px solid #eee">${r[0]}</td><td style="border-bottom:1px solid #eee"><b>${esc(r[1])}</b></td></tr>`).join("")}</table><p style="font-size:12px;color:#888">Terima kasih telah memilih kami. Tim kami akan menghubungi Anda melalui WhatsApp.</p></div>`;
    const r=await fetch("https://api.resend.com/emails",{method:"POST",headers:{Authorization:"Bearer "+RESEND_API_KEY,"Content-Type":"application/json"},body:JSON.stringify({from:FROM_EMAIL,to:[...new Set([b.email,ADMIN_EMAIL])],subject:`Bukti Pemesanan - ${b.nama} (${b.paket})`,html})});
    if(!r.ok)return res.status(502).json({error:"Resend: "+(await r.text())});
    res.json({ok:true});
  }catch(e){res.status(500).json({error:e.message})}
};
