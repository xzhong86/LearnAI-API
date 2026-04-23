#!/usr/bin/env ruby

require 'optparse'
require 'ostruct'
require 'openssl'
require 'base64'
require 'io/console' # interactive

class LineCipher
  ALGO = 'aes-256-gcm'
  # PBKDF2 parameters: increase iterations for more security
  ITERATIONS = 2_000
  KEY_LEN = 32
  IV_LEN = 12

  def initialize(password, salt)
    @key = OpenSSL::PKCS5.pbkdf2_hmac(password, salt,
                                      ITERATIONS, KEY_LEN, 'sha256')
  end

  def encrypt_line(plain_text)
    return "" if plain_text.strip.empty?

    cipher = OpenSSL::Cipher.new(ALGO).encrypt
    cipher.key = @key

    # Generate a deterministic IV based on the content itself
    # This ensures: Same Content + Same Key = Same IV = Same Ciphertext
    # We use HMAC-SHA256 truncated to 12 bytes to create a secure IV
    iv = OpenSSL::HMAC.digest('SHA256', @key, plain_text)[0, IV_LEN]
    cipher.iv = iv

    encrypted = cipher.update(plain_text) + cipher.final
    tag = cipher.auth_tag # 16 bytes authentication tag

    # Format: Base64(IV + TAG + CipherText)
    Base64.strict_encode64(iv + tag + encrypted)
  end

  def decrypt_line(encoded_text)
    return "" if encoded_text.strip.empty?

    combined = Base64.strict_decode64(encoded_text)
    
    # Extract components based on standard lengths
    iv  = combined[0, 12]
    tag = combined[12, 16]
    data = combined[28..-1]

    decipher = OpenSSL::Cipher.new(ALGO).decrypt
    decipher.key = @key
    decipher.iv = iv
    decipher.auth_tag = tag

    decipher.update(data) + decipher.final
  rescue => e
    "[ERROR: Decryption Failed - Check Password or Integrity]"
  end
end

def get_interactively_input(prompt = "Enter Password: ")
  File.open('/dev/tty', 'r+') do |tty|
    tty.print prompt
    tty.getpass("")
  end
rescue Errno::ENXIO, Errno::ENOENT
  print prompt
  STDIN.gets.chomp
end

def get_credentials_interactively(default_salt)
  password   = get_interactively_input("Enter Password: ")
  salt_input = get_interactively_input("Enter Salt (press Enter for default): ")
  salt = salt_input.empty? ? default_salt : salt_input
  [password, salt]
end

# CLI main
hopts = {}
OptionParser.new do |op|
  op.banner = "key-cipher.rb -e/-d FILE"
  op.on('-e', '--enc FILE', "encrypt a text file")
  op.on('-d', '--dec FILE', "decrypt a text file")
  op.on('-p', '--passwd PASSWD', "set pass word(or in ENV)")
  op.on('-s', '--salt SALT', "set salt for crypto use (or in ENV)")
  op.on('-i', '--interactive', "give passwd/salt interactively")
end.parse!(into: hopts)
opts = OpenStruct.new(hopts)

text_file = opts.enc || opts.dec
fail "encrypt or decrypt ?" if not text_file

passwd = opts.passwd || ENV['ENC_PW'] || ENV['PASSWD']
salt = opts.salt || ENV['ENC_SALT'] || ENV['SALT'] || "aiJ8Sa0ow3Ae"
if opts.interactive
  passwd, salt = get_credentials_interactively(salt)
end
fail "missing passwd" if not passwd

$stderr.puts "passwd=#{passwd}, salt=#{salt}"
vault = LineCipher.new(passwd, salt)

File.foreach(text_file) do |line|
  if opts.enc
    puts vault.encrypt_line(line.chomp)
  else
    puts vault.decrypt_line(line.chomp)
  end
end
