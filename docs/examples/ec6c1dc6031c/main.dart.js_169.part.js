((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
puD(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.d1([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qlT(d,e,f){var x
A:{if(D.ck===d||D.pC===d){x=e-f
break A}if(D.vu===d){x=e-0.5857864376269049*f
break A}if(D.aiC===d||D.aiD===d){x=e
break A}if(D.aiE===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
oJS(d,e){var x,w=B.mO(d,e,0.3333333333333333)
w.toString
x=B.mO(d,e,0.6666666666666666)
x.toString
return new B.d1([d,w,x,e])},
pqL(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.d1([v,new B.p(s+t*m,u+w*m),new B.p(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
oIS(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.pqL(new A.nqt(),new A.nqu(),2)
case 5:return A.pqL(new A.nqv(),new A.nqw(),2)
case 1:return D.eaQ
case 2:return B.a([A.oJS(C.k4,C.dg)],y.e)
case 3:return B.a([A.oJS(C.k4,G.z7),A.oJS(G.z7,C.dg)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cG(x)))
v=new A.nqx()
u=B.a([C.k4],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.p(v.$2(1-(t-1)/x,e),r))
u.push(new B.p(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mO(s,p,0.3333333333333333)
o.toString
n=B.mO(s,p,0.6666666666666666)
n.toString
x.push(new B.d1([s,o,n,p]))}return x}},
qsI(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.p((i+t)/2,(h+s)/2)
C.d.kw(f,w)
C.d.a6q(f,w,B.a([new B.d1([p,new B.p(r,l),new B.p(i,h),g]),new B.d1([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
puZ(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eJ(8,D.f3A,!1,y.S)
for(x=y.e,w=J.cF(d),v=0;v<6;++v){u=D.Yx[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.qsI(A.oIS(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.d1([new B.p(o.a+m.a*t,o.b+m.b*t),new B.p(l.a+k.a*t,l.b+k.b*t),new B.p(j.a+i.a*t,j.b+i.b*t),new B.p(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
nvj(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.Yx[x]===d?1:0)
return w},
oJR(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cF(d),w=J.cF(e),v=0;v<x.gaf(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
agS(d){var x,w,v
for(x=J.cF(d),w=0,v=1;v<x.gaf(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.Yx[w]},
eTv(d){var x,w,v,u=A.agS(d).a
for(x=J.cF(d),w=0;w<x.gaf(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
u8(d,e,f,g,h){var x=null
return new A.ne(h,x,d,f,e?D.b6I:D.FT,x,x,x,0,g)},
Yp(d){var x,w,v,u=null
A:{if(d instanceof A.ne){x=d
break A}if(d instanceof B.cr){w=d.a
v=d.b
x=A.u8(v,!1,u,w,D.ck)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.u8(v,!1,u,w,D.pC)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.u8(v,!1,u,w,D.vu)
break A}if(d instanceof B.lR){w=d.a
x=A.u8(C.bx,!0,u,w,D.ck)
break A}x=u
break A}return x},
paf(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.oJR(d.gail(),e.gail(),f)
if(d.gazx()||e.gazx()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.oJR(d.aGn(v),e.aGn(v),f))
u=C.d.cM(w,new A.hy7())
t=B.fM(d.a,e.a,f)
s=A.agS(x)
r=A.agS(w[0])
q=A.agS(w[1])
p=A.agS(w[2])
o=A.agS(w[3])
n=B.rq(d.d,e.d,f)
n.toString
m=A.puD(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bt(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eTv(x)
if(u)w=null
j=B.q1(d.x,e.x,f)
i=B.bt(d.y,e.y,f)
i.toString
return new A.ne(s,new A.ddi(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fM(d.a,e.a,f)
t=A.agS(x)
s=B.rq(d.d,e.d,f)
s.toString
r=A.puD(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bt(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eTv(x)
o=B.q1(d.x,e.x,f)
n=B.bt(d.y,e.y,f)
n.toString
return new A.ne(t,null,s,q,r,p,null,o,n,w)},
q_Z(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bA(d[x],e[x]))return!1
return!0},
OY:function OY(d,e){this.a=d
this.b=e},
nqt:function nqt(){},
nqu:function nqu(){},
nqv:function nqv(){},
nqw:function nqw(){},
nqx:function nqx(){},
ddi:function ddi(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hyg:function hyg(){},
ne:function ne(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
hyc:function hyc(){},
hy7:function hy7(){},
hyb:function hyb(){},
hy8:function hy8(d,e){this.a=d
this.b=e},
hya:function hya(d,e,f){this.a=d
this.b=e
this.c=f},
hy9:function hy9(d,e){this.a=d
this.b=e},
hy6:function hy6(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hyd:function hyd(){},
mo:function mo(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hye:function hye(d){this.a=d},
hyf:function hyf(){},
ecN:function ecN(){},
ecO:function ecO(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[307],A)
D=c[856]
E=c[581]
G=c[807]
H=c[340]
F=c[403]
A.OY.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.ddi.prototype={
gaCk(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cM(this.gaCk(),new A.hyg())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ddi&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aM(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
mr(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.an(s,", ")+")"},
N(d){return this.mr()}}
A.ne.prototype={
gBP(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gail(){var x=this.r
return x==null?A.nvj(this.b):x},
gazx(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aGn(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaCk()[d]
if(w!=null)return A.nvj(w)
return this.gail()},
gafM(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.ck){w=x.c
w=w==null?null:C.d.cM(w.gaCk(),new A.hyc())
w=w!==!1}return w},
aLn(d,e){var x=this,w=x.x
return new A.ne(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.J:w).G(0,d),Math.max(x.y,e),x.a)},
ri(d){return this.aLn(d,0)},
gf1(){var x=this.a.gi8()
return new B.L(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bi(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bi(0,d)
return new A.ne(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
ajU(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.FT
return new A.ne(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bg(d){var x=null
return this.ajU(x,x,x,d,x)},
jI(d){var x=null
return this.ajU(d,x,x,x,x)},
aIp(d,e){return this.ajU(d,e,null,null,null)},
kd(d,e){var x=A.Yp(d)
if(x!=null)return A.paf(x,this,e)
return this.uA(d,e)},
kn(d,e){var x=A.Yp(d)
if(x!=null)return A.paf(this,x,e)
return this.uB(d,e)},
bgm(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a4(a4),a1=d.x,a2=a1==null?null:a1.a4(a4)
if(a2==null)a2=C.J
x=a3.aB(-a5)
w=new A.hyb()
v=new A.hy9(new A.hy8(d,w),new A.hya(d,Math.max(x.gaD()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.C
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gazx()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aGn(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eJ(4,d.gail(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].u8(0,C.av)
o=g[1].u8(0,C.av)
f=g[2].u8(0,C.av)
e=B.qI(x,g[3].u8(0,C.av),f,a1,o).Gg()
return new B.bG(x,B.a([new B.aq(e.e,e.f),new B.aq(e.r,e.w),new B.aq(e.x,e.y),new B.aq(e.z,e.Q)],y.K),m)},
a2e(d,e,f){var x=this.bgm(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qI(x.a,w[3],t,v,u)},
cB5(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.p(e,d),new B.p(a0,d),new B.p(a0,a1),new B.p(e,a1)],y.g)
a1=$.C()
e=B.a([],y.v)
x=new B.ac(a1.r,C.O,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.hy6(a2,v,s,r)
p=q.$1(C.k4)
u=p.a
t=p.b
if(v===0){u=new B.bo(u,t)
e.push(u)
t=x.f
if(t!=null)u.bM(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.ap(u,t)
e.push(u)
t=x.f
if(t!=null)u.bM(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.oIS(a1,s,r):A.puZ(w,s,r)
else{n=a5[v]
o=A.eTv(n)==null?A.oIS(A.agS(n),s,r):A.puZ(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.B)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.oC(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bM(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.I(new B.de())
return x},
CP(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gafM()){x=new B.ac($.C().r,C.O,null,null,B.a([],y.v))
x.I(new B.eE(p.a2e(d,e,f)))
return x}x=$.pId()
B.mL(p)
w=x.a.get(p)
if(w==null){w=B.av(y.z,y.i)
x.a2(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bG(new B.D(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gaf(w)>=8)w.bX(0)
q=p.bgm(new B.y(0,0,0+v,0+t),e,f)
r=p.cB5(q.a,q.b,q.c)
w.a2(0,s,r)}return r.bL(new B.p(x,u))},
cN(d,e){return this.CP(d,e,0)},
ih(d){return this.cN(d,null)},
hg(d,e){return this.CP(d,e,this.a.gi8())},
mt(d){return this.hg(d,null)},
gqq(){return!0},
mS(d,e,f,g){if(this.gafM())d.c1(this.a2e(e,g,0),f)
else d.aa(this.CP(e,g,0),f)},
wl(d,e,f){return this.mS(d,e,f,null)},
fN(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b7)return
x=t.b
if(x===0){if(u.gafM())d.c1(u.a2e(e,f,0),t.lh())
else d.aa(u.CP(e,f,0),t.lh())
return}if(u.gafM()){x=u.a2e(e,f,-t.gwC())
w=u.a2e(e,f,t.gi8())
$.C()
v=B.G()
v.r=t.a.gt()
d.y8(x,w,v)
return}d.aa(u.CP(e,f,-(x*t.d)/2),t.lh())},
K(d,e){return this.fN(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.ne&&e.a.j(0,x.a)&&e.b===x.b&&J.I(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bA(e.r,x.r)&&A.q_Z(e.w,x.w)&&J.I(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dc(v)
x=w.w
if(x==null)x=null
else x=B.dc(new B.rv(x,new A.hyd(),B.aO(x).m("rv<1,a8?>")))
return B.aM(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gBP())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.an(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.mr()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.mo.prototype={
he(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
bpq(d,e){var x,w,v,u=this,t=null,s=d===E.bp
if(s||d===E.bd)x=C.bx
else{x=u.he(d)
x=B.fE(new B.aq(x,x))}w=s?D.b6I:D.FT
v=s?u.r:t
return new A.ne(u.a,t,x,v,w,u.w,t,t,0,e)},
F0(d){return this.bpq(d,C.p)},
aHi(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bd
x=d.b
if(x==null)x=E.bd
w=d.c
if(w==null)w=E.bd
v=d.d
if(v==null)v=E.bd
if(i===x&&x===w&&w===v)return k.bpq(i,e)
u=new A.hye(k)
t=new A.hyf()
s=C.d.k(B.a([i,x,w,v],y.U),E.bp)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.ne(k.a,j,new H.iM(r,q,p,u),l,new B.d1([o,n,m,t]),k.w,j,j,0,e)},
q7(d){return this.aHi(d,C.p)},
tR(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mo(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Li(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mo(v,u,t,s,r,q,x.r,w)},
bqB(d){var x=null
return this.Li(x,d,x,x,x,x)},
bqM(d){var x=null
return this.Li(x,x,x,x,d,x)},
bqH(d){var x=null
return this.Li(x,x,x,d,x,x)},
bqF(d){var x=null
return this.Li(x,x,d,x,x,x)},
bqA(d){var x=null
return this.Li(d,x,x,x,x,x)},
bqO(d){var x=null
return this.Li(x,x,x,x,x,d)},
ajV(d,e,f,g,h){return this.Li(d,e,f,g,h,null)},
a5_(d,e,f,g){return this.Li(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mo&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bA(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dc(w)
return B.aM(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.ecN.prototype={}
A.ecO.prototype={}
var z=a.updateTypes(["z(OY?)","aq(mP)","q(mP)"])
A.nqt.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:229}
A.nqu.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:229}
A.nqv.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:229}
A.nqw.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:229}
A.nqx.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cr(e*d)/e},
$S:14}
A.hyg.prototype={
$1(d){return d==null},
$S:z+0}
A.hyc.prototype={
$1(d){return d==null||d===D.ck},
$S:z+0}
A.hy7.prototype={
$1(d){return A.eTv(d)==null},
$S:1812}
A.hyb.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cF(d),w=0,v=0;v<6;++v){u=D.Yx[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qlT(u,e,f)}return w},
$S:731}
A.hy8.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:731}
A.hya.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eX(this.c.$3(d,x,e)),0))},
$S:1814}
A.hy9.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aq(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a4I(w,new B.aq(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1815}
A.hy6.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.ejB[w].bi(0,d.a*x.c)).av(0,D.e47[w].bi(0,d.b*x.d))},
$S:339}
A.hyd.prototype={
$1(d){return d},
$S:443}
A.hye.prototype={
$1(d){var x
if(d===E.bd||d===E.bp)x=C.av
else{x=this.a.he(d)
x=new B.aq(x,x)}return x},
$S:z+1}
A.hyf.prototype={
$1(d){return d===E.bp?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.OY,B.fY)
v(B.d7,[A.nqt,A.nqu,A.nqv,A.nqw,A.hyg,A.hyc,A.hy7,A.hyb,A.hy8,A.hy9,A.hy6,A.hyd,A.hye,A.hyf])
v(B.dX,[A.nqx,A.hya])
v(B.a8,[A.ecO,A.ecN])
w(A.ddi,A.ecO)
w(A.ne,B.df)
w(A.mo,A.ecN)
x(A.ecN,B.bC)
x(A.ecO,B.bC)})()
B.cw(b.typeUniverse,JSON.parse('{"ne":{"df":[],"f4":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("qU"),b:x("o<V<q>>"),g:x("o<p>"),v:x("o<eK>"),K:x("o<aq>"),U:x("o<mP>"),e:x("o<+(p,p,p,p)>"),s:x("o<m>"),n:x("o<q>"),m:x("o<OY?>"),H:x("V<q>"),i:x("im"),z:x("+(D,nu?,q)"),S:x("+(p,p,p,p)"),Q:x("r2")}})();(function constants(){var x=a.makeConstList
D.vu=new A.OY(2,"bevel")
D.ck=new A.OY(0,"round")
D.FT=new B.d1([0,0,0,0])
D.e47=x([C.k4,C.dg,F.K2,F.oq],y.g)
D.pC=new A.OY(1,"continuous")
D.aiC=new A.OY(3,"notch")
D.aiD=new A.OY(4,"step")
D.aiE=new A.OY(5,"concave")
D.Yx=x([D.ck,D.pC,D.vu,D.aiC,D.aiD,D.aiE],B.M("o<OY>"))
D.eDN=new B.p(0.72,0)
D.eEk=new B.p(0.44,0)
D.b_i=new B.p(0.22,0.22)
D.f3o=new B.d1([C.k4,D.eDN,D.eEk,D.b_i])
D.eCH=new B.p(0,0.44)
D.eD5=new B.p(0,0.72)
D.f3q=new B.d1([D.b_i,D.eCH,D.eD5,C.dg])
D.eaQ=x([D.f3o,D.f3q],y.e)
D.ejB=x([C.dg,F.K2,F.oq,C.k4],y.g)
D.vt=new A.mo(D.ck,4,8,12,16,28,null,null)
D.b6I=new B.d1([1,1,1,1])
D.f3A=new B.d1([C.H,C.H,C.H,C.H])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"qQN","pId",()=>B.qy("RawCornerBorder paths"))})()};
(a=>{a["hUw6mcZOfhwsrX5trAGs62Ik9g0="]=a.current})($__dart_deferred_initializers__);