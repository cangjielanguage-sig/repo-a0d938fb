main(){
    let varray = VArray<Int64, $5>(repeat: 0)//构造了一个长度是5的Int64值类型数组，每个元素的值是0
    let varray2 = VArray<Int64, $5>{i => i}//构造了一个长度是5的Int64值类型数组，每个元素的值分别是0 1 2 3 4 
    
}