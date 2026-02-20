# frozen_string_literal: true

require File.join(File.dirname(__FILE__), 'gilded_rose')

RSpec.describe GildedRose do
  def update(name, sell_in, quality)
    items = [Item.new(name, sell_in, quality)]
    GildedRose.new(items).update_quality
    items[0]
  end

  describe 'Normal item' do
    it 'decreases sell_in and quality by 1' do
      item = update('Normal Item', 10, 20)
      expect(item.sell_in).to eq 9
      expect(item.quality).to eq 19
    end

    it 'degrades quality twice as fast after sell date' do
      item = update('Normal Item', 0, 20)
      expect(item.quality).to eq 18
    end

    it 'never has negative quality' do
      item = update('Normal Item', 5, 0)
      expect(item.quality).to eq 0
    end

    it 'never has negative quality even after sell date' do
      item = update('Normal Item', -1, 0)
      expect(item.quality).to eq 0
    end

    it 'degrades by 1 when quality is 1 past sell date' do
      item = update('Normal Item', 0, 1)
      expect(item.quality).to eq 0
    end

    it 'does not change the name' do
      item = update('foo', 0, 0)
      expect(item.name).to eq 'foo'
    end
  end

  describe 'Aged Brie' do
    it 'increases quality as it ages' do
      item = update('Aged Brie', 10, 20)
      expect(item.quality).to eq 21
    end

    it 'increases quality twice as fast after sell date' do
      item = update('Aged Brie', 0, 0)
      expect(item.quality).to eq 2
    end

    it 'never exceeds quality of 50' do
      item = update('Aged Brie', 5, 50)
      expect(item.quality).to eq 50
    end

    it 'caps at 50 even when expired' do
      item = update('Aged Brie', 0, 49)
      expect(item.quality).to eq 50
    end

    it 'decreases sell_in' do
      item = update('Aged Brie', 5, 10)
      expect(item.sell_in).to eq 4
    end
  end

  describe 'Sulfuras, Hand of Ragnaros' do
    it 'never changes quality' do
      item = update('Sulfuras, Hand of Ragnaros', 0, 80)
      expect(item.quality).to eq 80
    end

    it 'never changes sell_in' do
      item = update('Sulfuras, Hand of Ragnaros', 5, 80)
      expect(item.sell_in).to eq 5
    end

    it 'remains unchanged with negative sell_in' do
      item = update('Sulfuras, Hand of Ragnaros', -1, 80)
      expect(item.quality).to eq 80
      expect(item.sell_in).to eq(-1)
    end
  end

  describe 'Backstage passes to a TAFKAL80ETC concert' do
    let(:name) { 'Backstage passes to a TAFKAL80ETC concert' }

    it 'increases quality by 1 when more than 10 days' do
      item = update(name, 15, 20)
      expect(item.quality).to eq 21
    end

    it 'increases quality by 2 when 10 days or less' do
      item = update(name, 10, 20)
      expect(item.quality).to eq 22
    end

    it 'increases quality by 2 at exactly 6 days' do
      item = update(name, 6, 20)
      expect(item.quality).to eq 22
    end

    it 'increases quality by 3 when 5 days or less' do
      item = update(name, 5, 20)
      expect(item.quality).to eq 23
    end

    it 'increases quality by 3 at exactly 1 day' do
      item = update(name, 1, 20)
      expect(item.quality).to eq 23
    end

    it 'drops quality to 0 after the concert' do
      item = update(name, 0, 20)
      expect(item.quality).to eq 0
    end

    it 'never exceeds quality of 50' do
      item = update(name, 5, 49)
      expect(item.quality).to eq 50
    end
  end

  describe 'Conjured item' do
    it 'behaves like a normal item' do
      item = update('Conjured Mana Cake', 10, 20)
      expect(item.sell_in).to eq 9
      expect(item.quality).to eq 19
    end

    it 'degrades twice as fast after sell date like normal' do
      item = update('Conjured Mana Cake', 0, 10)
      expect(item.quality).to eq 8
    end
  end

  describe 'multiple items' do
    it 'updates all items independently' do
      items = [
        Item.new('Normal Item', 5, 10),
        Item.new('Aged Brie', 3, 20)
      ]
      GildedRose.new(items).update_quality
      expect(items[0].quality).to eq 9
      expect(items[1].quality).to eq 21
    end
  end
end
