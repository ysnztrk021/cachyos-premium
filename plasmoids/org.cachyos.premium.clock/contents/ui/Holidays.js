.pragma library
// Gregorian Easter (Meeus/Jones/Butcher). Belgian statutory dates,
// excluding employer-specific replacement days.
function easter(y) {
    var a=y%19,b=Math.floor(y/100),c=y%100,d=Math.floor(b/4),e=b%4;
    var f=Math.floor((b+8)/25),g=Math.floor((b-f+1)/3);
    var h=(19*a+b-d-g+15)%30,i=Math.floor(c/4),k=c%4;
    var l=(32+2*e+2*i-h-k)%7,m=Math.floor((a+11*h+22*l)/451);
    var n=h+l-7*m+114;
    return new Date(y,Math.floor(n/31)-1,n%31+1,12);
}
function name(date) {
    var y=date.getFullYear(),m=date.getMonth()+1,d=date.getDate();
    var fixed={"1-1":"Nouvel An","5-1":"Fête du travail","7-21":"Fête nationale","8-15":"Assomption","11-1":"Toussaint","11-11":"Armistice","12-25":"Noël"};
    if (fixed[m+"-"+d]) return fixed[m+"-"+d];
    var p=easter(y);
    var offsets=[1,39,50], labels=["Lundi de Pâques","Ascension","Lundi de Pentecôte"];
    for(var j=0;j<offsets.length;j++) {
        var t=new Date(p.getTime()); t.setDate(t.getDate()+offsets[j]);
        if(t.getMonth()+1===m && t.getDate()===d) return labels[j];
    }
    return "";
}
